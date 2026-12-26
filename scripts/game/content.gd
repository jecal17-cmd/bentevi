extends RefCounted
## Conteúdo do jogo: capítulos, vistas, itens, dicas e os 31 mineiros.
## Posições das áreas de toque ficam em hotspots.gd.

const Hotspots := preload("res://scripts/game/hotspots.gd")
const I18n := preload("res://scripts/game/i18n.gd")

const CHAPTERS := {
	0: {"title": "Prólogo — A Estação", "start_view": "bilheteria", "plates": 3},
	1: {"title": "Capítulo 1 — O Velório", "start_view": "salao", "plates": 3},
	2: {"title": "Capítulo 2 — A Botica", "start_view": "balcao", "plates": 3},
	3: {"title": "Capítulo 3 — O Quarto de Costura", "start_view": "costura", "plates": 3},
	4: {"title": "Capítulo 4 — A Capela", "start_view": "nave", "plates": 3},
	5: {"title": "Capítulo 5 — A Mina da Aurora", "start_view": "bocamina", "plates": 3},
	6: {"title": "Epílogo — A Gaiola", "start_view": "cocheira", "plates": 3},
}
const LAST_PLAYABLE_CHAPTER := 6

## Vistas de cada capítulo formam um anel: as setas giram entre elas.
const VIEWS := {
	"bilheteria": {"chapter": 0, "title": "Bilheteria", "next": "estacao", "prev": "estacao"},
	"estacao": {"chapter": 0, "title": "Plataforma", "next": "bilheteria", "prev": "bilheteria"},
	"salao": {"chapter": 1, "title": "Salão do velório", "next": "relogios", "prev": "espelho"},
	"relogios": {"chapter": 1, "title": "Parede dos relógios", "next": "espelho", "prev": "salao"},
	"espelho": {"chapter": 1, "title": "Espelho", "next": "salao", "prev": "relogios"},
	"balcao": {"chapter": 2, "title": "Balcão da botica", "next": "herbario", "prev": "laboratorio"},
	"herbario": {"chapter": 2, "title": "Armário do herbário", "next": "laboratorio", "prev": "balcao"},
	"laboratorio": {"chapter": 2, "title": "Bancada de Augusto", "next": "balcao", "prev": "herbario"},
	"costura": {"chapter": 3, "title": "Mesa da máquina", "next": "manequim", "prev": "bastidor"},
	"manequim": {"chapter": 3, "title": "Manequim", "next": "bastidor", "prev": "costura"},
	"bastidor": {"chapter": 3, "title": "Manto dos nomes", "next": "costura", "prev": "manequim"},
	"nave": {"chapter": 4, "title": "Altar", "next": "confessionario", "prev": "coro"},
	"confessionario": {"chapter": 4, "title": "Confessionário", "next": "coro", "prev": "nave"},
	"coro": {"chapter": 4, "title": "Campanário", "next": "nave", "prev": "confessionario"},
	"bocamina": {"chapter": 5, "title": "Boca da mina", "next": "escritorio", "prev": "galeria"},
	"escritorio": {"chapter": 5, "title": "Escritório da mina", "next": "galeria", "prev": "bocamina"},
	"galeria": {"chapter": 5, "title": "Galeria", "next": "bocamina", "prev": "escritorio"},
	"cocheira": {"chapter": 6, "title": "Cocheira", "next": "quarto", "prev": "poco"},
	"quarto": {"chapter": 6, "title": "Quarto do coronel", "next": "poco", "prev": "cocheira"},
	"poco": {"chapter": 6, "title": "Poço velho", "next": "cocheira", "prev": "quarto"},
}

## Vistas trancadas até a marca: a seta não entra (o campanário só abre com a chave de dentro).
const VIEW_LOCKS := {"coro": ["campanario_aberto", "A porta do campanário está trancada."],
	"galeria": ["grade_aberta", "A grade da mina está fechada com corrente e cadeado."],
	"poco": ["portao_aberto", "O portão do quintal está trancado."]}

## doc: true = documento, mostrado como papel. back = o que há no verso.
const ITEMS := {
	"camera": {"name": "Câmera", "desc": "Minha câmera de fole. Cada chapa guarda um lugar como ele é... ou como foi."},
	"bilhete": {
		"name": "Bilhete", "doc": true,
		"desc": "Estrada de Ferro Oeste de Minas.\nRio de Janeiro → São Lázaro das Cinzas.\n13 de agosto de 1899.\nPassageira: Lúcia Vaz, 7 anos.",
		"back": "No verso, a lápis:\n\"Assento 14. Acompanhante: C. Monteverde.\"",
	},
	"chave": {"name": "Chave", "desc": "Uma chave de latão. Em 1899 ela ainda brilhava."},
	"pinca": {"name": "Pinça de revelação", "short": "Pinça", "desc": "A pinça de bambu da câmara escura. Tira a chapa do banho sem queimar os dedos."},
	"telegrama": {
		"name": "Telegrama", "doc": true,
		"desc": "TELEGRAMMA · S. LÁZARO DAS CINZAS · 14 AGO 1899\nAO CHEFE DA ESTAÇÃO:\nO CARRO DO CASARÃO SÓ VEM AO SINAL DE SEMPRE PT\nO APITO REPETE O SINO DA MATRIZ PT\nNINGUÉM SOBE SEM O CARRO PT\n— J. M.",
		"back": "As bordas estão queimadas. No canto, a lápis:\n\"O sino toca fora de hora para quem sabe ouvir.\"",
	},
	"apito": {"name": "Apito do chefe da estação", "short": "Apito", "desc": "Apito de latão, preso a uma corrente. Ainda tem gosto de ferrugem."},
	"carta": {
		"name": "Carta", "doc": true,
		"desc": "Não há tinta. A mensagem foi bordada em linha amarela:\n\n\"O bem-te-vi viu.\nVolte para casa.\n— C.\"",
		"back": "No avesso do bordado, um pequeno pássaro de peito amarelo... e um número em ponto-cruz: 14.",
	},
	"bilhete_ester": {
		"name": "Recado de Ester", "short": "Recado", "doc": true,
		"desc": "\"Seja bem-vinda, senhora Vaz.\nA família repousa.\nPor respeito ao meu marido,\nnão descubra o espelho.\n— Ester Monteverde\"",
	},
	"fosforos": {"name": "Fósforos", "desc": "Uma caixa de fósforos de pau. Restam poucos."},
	"medalha_torre": {"name": "Medalha (torre)", "short": "Torre", "desc": "Medalha de Santa Bárbara, padroeira dos mineiros. Uma torre gravada."},
	"medalha_muleta": {"name": "Medalha (muleta)", "short": "Muleta", "desc": "Medalha de São Lázaro. Uma muleta gravada. Fria, como se ninguém a tocasse há anos."},
	"medalha_sol": {"name": "Medalha (sol)", "short": "Sol", "desc": "Medalha de Nossa Senhora da Aurora. Um sol nascente — o mesmo nome da mina."},
	"atestado": {
		"name": "Atestado", "doc": true,
		"desc": "ATESTADO DE ÓBITO\nJoaquim Monteverde, 71 anos.\nCausa: o coração.\nHora oficial: 2h40.\n\nDr. Augusto Monteverde, médico e filho.",
		"back": "No verso, outra letra, tremida:\n\"Os relógios não mentem.\"",
	},
	"chave_corda": {"name": "Chave de corda", "short": "Corda", "desc": "Chave de dar corda, de latão. Veio de 1899 e ainda está morna."},
	"pepita": {"name": "Pepita", "desc": "Uma pepita de ouro coberta de terra escura. Terra da Mina da Aurora."},
	"chavinha": {"name": "Chavinha", "desc": "Uma chave miúda, de cômoda. Cheira a sachê de alfazema."},
	"chave_porta": {"name": "Chave da porta", "short": "Porta", "desc": "Chave grande, de ferro. Em 1899 ela estava na fechadura, do lado de dentro."},
	"receita": {
		"name": "Página arrancada", "short": "Receita", "doc": true,
		"desc": "Receituário de A. M. — 14 de agosto de 1899.\n\nPara fazer esquecer.\nQuatro ervas, moídas nesta ordem:\nalface-brava, mulungu, tília\ne papoula-da-califórnia.\nAdoçar com mel. A dose, pela idade.",
		"back": "No verso, um passarinho desenhado a lápis, com letra de criança.",
	},
	"atestado_branco": {
		"name": "Atestado em branco", "short": "Em branco", "doc": true,
		"desc": "ATESTADO DE ÓBITO\nNome: ____________\nCausa: febre.\n\nDr. Augusto Monteverde.\n\nAssinado antes de alguém morrer.",
	},
	"chave_escrivaninha": {"name": "Chave da escrivaninha", "short": "Chave", "desc": "Chave de latão, com uma etiqueta: \"Escr.\". Estava na gavetinha da balança."},
	"atestados": {
		"name": "Trinta e um atestados", "short": "Atestados", "doc": true,
		"desc": "Um maço amarrado com barbante preto.\nTrinta e um atestados de óbito.\nTodos de 14 de agosto de 1899.\nTodos com a mesma causa: febre.\nTodos assinados por Augusto.",
		"back": "No último, a mesma letra tremida do atestado do coronel:\n\"Não foi febre.\"",
	},
	"mao_pilao": {"name": "Mão de pilão", "short": "Pilão", "desc": "Mão de pilão de bronze, gasta de tanto moer. Cheira a ervas amargas."},
	"tesoura": {"name": "Tesoura de costureira", "short": "Tesoura", "desc": "Tesoura de ferro, pesada, de cabos pretos. Ainda corta fino."},
	"carretel_amarelo": {"name": "Carretel amarelo", "short": "Amarelo", "desc": "Um carretel de linha amarela, quase no fim. A mesma linha da carta que me trouxe até aqui."},
	# Canhoto, e não a passagem inteira: a menina viajou com a passagem; Celeste guardou o
	# canhoto. A passagem de volta do aparador (Cap. 1) é a da própria Celeste, nunca usada.
	"passagem": {
		"name": "Canhoto da passagem", "short": "Canhoto", "doc": true,
		"desc": "Estrada de Ferro Oeste de Minas. Canhoto.\nSão Lázaro das Cinzas → Rio de Janeiro.\n14 de agosto de 1899, trem das 5h10.\nUma criança.",
		"back": "No verso, a lápis, na letra de Celeste:\n\"Rua do Catete, 112.\nQue não volte nunca.\"",
	},
	"chave_bau": {"name": "Chave do baú", "short": "Baú", "desc": "Chave redonda, de baú de viagem. Estava enrolada em linha amarela no fundo da caixa de carretéis."},
	"vestido_menina": {
		"name": "Vestidinho de viagem", "short": "Vestido", "doc": true,
		"desc": "Um vestido de viagem de criança, de lã escura.\nNunca foi usado: a barra está só alinhavada.\nNão deu tempo de terminar.",
		"back": "Na gola, bordado em linha amarela:\nL. V.",
	},
	"folheto": {
		"name": "Folheto da missa", "short": "Folheto", "doc": true,
		"desc": "Missa de sétimo dia pela alma do\nCel. Joaquim Monteverde.\nCapela de Santa Bárbara.",
	},
	"apagador": {"name": "Apagador de velas", "short": "Apagador", "desc": "Um apagador de velas de latão, de haste comprida e fina. Cabe num buraco de fechadura."},
	"cabeca": {"name": "Cabeça de madeira", "short": "Cabeça", "desc": "A cabeça de um mineiro de madeira, de chapéu e lamparina. Estava enrolada num pano, dentro do sino grande."},
	"chave_cruz": {"name": "Chave da cruz", "short": "Chave", "desc": "Chave de ferro com uma cruz no anel. Estava no peito oco do mineiro de madeira."},
	"boneca": {
		"name": "Boneca de madeira", "short": "Boneca", "doc": true,
		"desc": "Uma boneca de madeira, do tamanho de uma mão.\nNo pescoço, uma volta de linha amarela.",
		"back": "Na base, entalhado:\n\"L., nascida no dia da santa.\nQue viva longe.\"",
	},
	"chave_fecho": {"name": "Chave do fecho", "short": "Fecho", "desc": "Chavinha de latão, de fecho de livro. Estava na gaveta do genuflexório."},
	"grade": {"name": "Grade do confessionário", "short": "Grade", "desc": "A grade de madeira que separa o padre de quem se confessa. Furos irregulares. Numa borda, uma cruz de duas travessas entalhada."},
	"carta_coronel": {
		"name": "Carta do coronel", "short": "Carta", "doc": true,
		"desc": "Bento,\nAbrir só depois da minha morte, e por ninguém da família.\nA galeria nova ia mostrar o ouro que eu desviava. O seguro da mina pagava mais. Na madrugada de 14 de agosto mandei fechar a galeria e acender o pavio com os homens lá dentro. Eu sabia.\nAugusto assinou e Ester calou porque eu mandei. Não peço perdão. Peço silêncio.\n— Joaquim Monteverde",
		"back": "Embaixo, outra letra:\n\"Não o absolvi. Guardei até a morte dele. A cabeça do mineiro de madeira ficou no sino grande: só a acha quem dobrar por eles. Que alguém de fora veja. — B.\"\n\nO lacre foi rompido uma vez e colado de novo com linha amarela.",
	},
	# Capítulo 2, etapas novas (0.8.0): a ordem do coronel e a resposta de Augusto, em tinta de limão.
	"bilhete_jm": {
		"name": "Bilhete do coronel", "short": "Bilhete", "doc": true,
		"desc": "Estava debaixo do frasco de arsênico, dobrado em quatro:\n\n\"Para a menina. Hoje.\n— J. M.\"",
		"back": "O verso parece em branco. Cheira a limão.",
	},
	"bilhete_jm_lido": {
		"name": "Bilhete do coronel", "short": "Bilhete", "doc": true,
		"desc": "Estava debaixo do frasco de arsênico, dobrado em quatro:\n\n\"Para a menina. Hoje.\n— J. M.\"",
		"back": "No verso, o calor fez aparecer a letra de Augusto, em tinta de limão:\n\n\"Não. Dei a ela o chá. Esquecer basta.\n— A.\"",
	},
	# Capítulo 5 (0.8.0).
	"pe_de_cabra": {"name": "Pé de cabra", "short": "Pé de cabra", "desc": "Ferro de mina, torto na ponta. Pesa como vinte e cinco anos."},
	"retalho": {
		"name": "Retalho bordado", "short": "Retalho", "doc": true,
		"desc": "Um retalho de linho, preso à ponta da linha amarela.\nBordado: um pássaro de peito amarelo.",
		"back": "Embaixo do pássaro, em ponto-cruz:\n\"Conte as chapas.\"",
	},
	"chave_grade": {"name": "Chave do cadeado", "short": "Cadeado", "desc": "Chave de cadeado, amarrada em linha amarela. Celeste trancou a grade e deixou a chave para quem soubesse puxar."},
	"carbureto": {"name": "Carbureto", "desc": "Pedras cinzentas de carbureto, de uma lata nova de 1899. Molhadas, soltam um gás que cheira a alho e queima claro."},
	"lamparina": {"name": "Lamparina de carbureto", "short": "Lamparina", "desc": "Lamparina de mineiro: carbureto no depósito de baixo, água no de cima, um gotejador, uma pederneira. Está seca."},
	"lamparina_acesa": {"name": "Lamparina acesa", "short": "Lamparina", "desc": "A chama chia, clara e firme. Com ela, posso descer."},
	"cartao_14": {
		"name": "Cartão de ponto nº 14", "short": "Cartão 14", "doc": true,
		"desc": "MINA DA AURORA · CARTÃO 14\nTomás Vaz\n14 de agosto de 1899\nEntrada: 3h01\nSaída: —",
		"back": "Meu pai não estava na escala daquela noite.",
	},
	"chave_mesa": {"name": "Chave da mesa", "short": "Mesa", "desc": "Chavinha de gaveta, presa ao pêndulo com cera."},
	"apolice": {
		"name": "Apólice de seguro", "short": "Apólice", "doc": true,
		"desc": "COMPANHIA GUANABARA DE SEGUROS · RIO DE JANEIRO\nApólice da Mina da Aurora.\nI. Cobre desabamento.\nII. Cobre inundação.\nIII. Cobre incêndio.\nIV. Não cobre sinistro provocado pelo segurado ou a seu mando.\nV. Aviso do sinistro em 30 dias.",
		"back": "Segurado: Cel. Joaquim Monteverde.\nO emblema da companhia é um guarda-chuva. É a mesma companhia em que eu trabalho.",
	},
	"recibo": {
		"name": "Recibo do seguro", "short": "Recibo", "doc": true,
		"desc": "COMPANHIA GUANABARA DE SEGUROS\nIndenização paga: 300:000$000.\n20 de setembro de 1899.\nCausa: desabamento natural da galeria nova.\nLaudo: Dr. A. Monteverde.",
		"back": "Os atestados da botica dizem \"febre\". O recibo diz \"desabamento\". As mesmas 31 mortes, duas causas.",
	},
	"chapa_14": {"name": "Chapa 14", "desc": "Chapa de latão, número 14. Ficou vinte e cinco anos no chão da travessa, junto das outras trinta."},
	"bilhete_tomas": {
		"name": "Bilhete do meu pai", "short": "Bilhete", "doc": true,
		"desc": "\"Lu, se o pai demorar, vai com a madrinha.\n— T.\"",
		"back": "Escrito às pressas, com carvão. Estava no bolso do casaco, num prego da galeria.",
	},
	"relatorio": {
		"name": "Relatório de perícia", "short": "Relatório", "doc": true,
		"desc": "COMPANHIA GUANABARA DE SEGUROS\nRelatório de perícia · Sinistro da Mina da Aurora, 14/08/1899.\nProvocado por: ______\nAceso por: ______\nAtestado por: ______\nPerita: Lúcia Vaz",
		"back": "Em branco. Uma perita só escreve um nome quando tem a prova.",
	},
	"relatorio_pronto": {
		"name": "Relatório assinado", "short": "Relatório", "doc": true,
		"desc": "COMPANHIA GUANABARA DE SEGUROS\nRelatório de perícia · Sinistro da Mina da Aurora, 14/08/1899.\nProvocado por: Joaquim Monteverde.\nAceso por: Damião Ramos, a mando dele.\nAtestado por: Augusto Monteverde.\nCláusula IV: a indenização de 1899 é nula.\nPerita: Lúcia Vaz",
		"back": "Anexo: os nomes dos 31 homens da galeria nova.",
	},
	"vale": {
		"name": "Vale de uma pepita", "short": "Vale", "doc": true,
		"desc": "VALE\nUma pepita de ouro.\nPelo serviço da madrugada de 14/08/99.\n— J. M.",
		"back": "No verso, outra letra, grossa: \"Devolvido. — D.\"",
	},
	"manivela": {"name": "Manivela do sarilho", "short": "Manivela", "desc": "Manivela de ferro, de ponta quadrada. Damião a tirou do sarilho do poço em 1899 e nunca mais a pôs de volta."},
	"chave_portao": {"name": "Chave do portão", "short": "Portão", "desc": "Chave grande e enferrujada, amarrada com fita de luto. Estava escondida no relógio do quarto, com o bilhete de Ester."},
}

## Onde cada item pode ser usado (id do ponto de toque).
const ITEM_TARGETS := {
	"chave": ["gaveta"],
	"fosforos": ["castical"],
	"medalha_torre": ["caixao"],
	"medalha_muleta": ["caixao"],
	"medalha_sol": ["caixao"],
	"chave_corda": ["pendulo"],
	"pinca": ["fogao"],
	"apito": ["trilhos"],
	"chavinha": ["gaveta_cima"],
	"chave_porta": ["porta"],
	"chave_escrivaninha": ["escrivaninha"],
	"mao_pilao": ["almofariz"],
	"tesoura": ["manequim"],
	"carretel_amarelo": ["caixa_carreteis"],
	"chave_bau": ["bau"],
	"folheto": ["porta_campanario"],
	"apagador": ["porta_campanario"],
	"cabeca": ["mineiro"],
	"chave_cruz": ["portinhola"],
	"chave_fecho": ["estante"],
	"grade": ["estante"],
	"bilhete_jm": ["alambique"],
	"pe_de_cabra": ["boca", "boca_2"],
	"chave_grade": ["boca"],
	"lamparina": ["bica"],
	"chave_mesa": ["gaveta_mesa"],
	"vale": ["carruagem"],
	"chave_portao": ["portao"],
	"manivela": ["sarilho"],
	"relatorio": ["escrivaninha_quarto"],
}

## Os 31 mineiros da Mina da Aurora (fictícios). O jogo completo esconde todos.
const MINERS := [
	"José Firmino da Silva, 34 anos, britador", "Benedito Alves, 41 anos, carregador",
	"Antônio Ribeiro, o Tonico, 19 anos, ajudante", "Sebastião Moreira, 52 anos, capataz",
	"Joaquim Pereira Lima, 28 anos, perfurador", "Raimundo Nonato, 37 anos, foguista",
	"Francisco das Chagas, 23 anos, carregador", "Manoel Bento, 45 anos, britador",
	"Luiz Gonzaga Prado, 31 anos, ferreiro", "Pedro Cândido, 26 anos, perfurador",
	"João Batista Cruz, 39 anos, madeireiro", "Geraldo Souza, 17 anos, ajudante",
	"Cícero Antunes, 48 anos, britador", "Domingos Ferreira, 33 anos, carregador",
	"Tomás Vaz, 36 anos, perfurador", "Vicente Paulo, 29 anos, foguista",
	"Expedito Gomes, 44 anos, carregador", "Olímpio Barbosa, 50 anos, britador",
	"Severino Matos, 22 anos, ajudante", "Belmiro Castro, 38 anos, madeireiro",
	"Lázaro Santana, 27 anos, perfurador", "Inácio Rocha, 35 anos, carregador",
	"Zacarias Lopes, 42 anos, britador", "Firmino Teles, 30 anos, ferreiro",
	"Bernardino Reis, 46 anos, carregador", "Agenor Dias, 24 anos, perfurador",
	"Hilário Campos, 55 anos, capataz", "Teodoro Nunes, 32 anos, foguista",
	"Valdomiro Assis, 20 anos, ajudante", "Arlindo Prates, 40 anos, britador",
	"Cândido Mendes, 18 anos, ajudante",
]

## Pontos escondidos com nomes: id → [índice do mineiro, onde estava escrito].
const NAME_SPOTS := {
	"nome_cerca": [0, "Riscado a canivete na cerca:"],
	"nome_portinha": [1, "Escrito a giz na porta da bilheteria:"],
	"nome_peitoril": [2, "Riscado no peitoril da janela:"],
	"nome_fogao": [3, "Gravado na porta do fogão, ainda quente:"],
	"nome_cavalete": [4, "Entalhado no cavalete do caixão:"],
	"nome_toalha": [5, "Bordado na barra da toalha:"],
	"nome_balcao": [8, "Riscado no tampo do balcão, sob a poeira:"],
	"nome_herbario": [9, "Numa etiqueta de gavetinha, no lugar do nome da erva:"],
	"nome_laboratorio": [10, "Na parede, a lápis, entre contas de cabeça:"],
	"nome_molde": [11, "A lápis, na borda do molde, entre as medidas:"],
	"nome_maquina": [12, "Gravado na base de ferro da máquina de costura:"],
	"nome_cadeira": [13, "Bordado por baixo do assento da cadeira de Celeste:"],
	"nome_pedal": [15, "Riscado na roda de ferro do pedal, gasta de tanto girar:"],
	"nome_perna": [16, "Na sola de uma perna de cera: \"Por Expedito, que volte inteiro\":"],
	"nome_corrimao": [17, "Riscado a canivete no corrimão da escada do campanário:"],
	"nome_proclamas": [18, "Nos proclamas da porta: \"Querem casar-se Severino Matos e Ana do Carmo\":"],
	"nome_vela": [20, "No cartãozinho de uma vela aos pés da santa: \"Pela saúde de Lázaro Santana\":"],
	"nome_vagonete": [21, "Riscado a prego na roda do vagonete tombado:"],
	"nome_poste": [22, "Riscado no poste onde o cavalo está amarrado: \"Santa Bárbara, guarde o Zacarias\":"],
	"nome_banco": [23, "Marcado a ferro quente no banco da guarita, com o sinal do ferreiro:"],
	"nome_parede_escritorio": [24, "A giz na parede do escritório, entre contas de vales:"],
	"nome_marmita": [25, "Riscado na tampa de uma marmita, ao lado do casaco:"],
	"nome_vagonete_galeria": [26, "A giz no vagonete da galeria: \"Capataz da turma da noite\":"],
	"nome_estribo": [27, "Riscado a canivete no estribo da carruagem:"],
	"nome_batente": [28, "A lápis no batente da janela do coronel, bem pequeno, como numa conta:"],
	"nome_torre": [29, "Riscado a prego na perna da torre do poço, na altura de um homem:"],
	"nome_mureta": [30, "Riscado na pedra da mureta do poço, quase apagado pela chuva:"],
}

## Três níveis por etapa: um empurrão, uma direção, a solução.
const HINTS := {
	"mala": ["O relógio lá fora parou numa hora estranha.", "A mala pede três números. Que horas o relógio marca?", "Abra a mala com o código 3-1-7."],
	"fotografar": ["Minha câmera guarda lugares. Talvez guarde mais do que isso.", "Toque em Fotografar para gastar uma chapa neste lugar.", "Vá até a plataforma e toque em Fotografar."],
	"revelar": ["A chapa guardou o lugar, mas a imagem ainda está escondida.", "Abra o Álbum e toque em Revelar.", "Na câmara escura, toque em Retirar quando o marcador estiver na faixa clara."],
	"bilhete": ["O banco da plataforma já foi novo um dia.", "Revele a foto da plataforma e entre nela.", "Dentro da foto de 1899, toque no bilhete sobre o banco."],
	"chave": ["A gaveta da bilheteria nem sempre esteve trancada.", "Fotografe a bilheteria, revele a chapa e entre na foto.", "Em 1899, toque na chave sobre o balcão."],
	"gaveta": ["Uma chave antiga para uma gaveta antiga.", "Volte para 1924 e toque na chave no inventário.", "Com a chave selecionada, toque na gaveta da bilheteria."],
	"escaninho": ["Um número se repete no bilhete e no avesso da carta.", "O bilhete diz \"Assento 14\"; a carta tem um 14 em ponto-cruz. Os escaninhos da bilheteria são numerados.", "Vire o bilhete e leia \"Assento 14\". Depois abra o escaninho XIV, na bilheteria de 1924."],
	"telegrama": ["Em 1899, o fogão da bilheteria estava aceso. Alguém queimava papéis.", "O papel está quente demais para os dedos. O que mais veio na mala?", "Entre na foto da bilheteria e use a pinça no fogão."],
	"sino": ["O telegrama fala do sino da matriz.", "Em 1924 o sino não toca. Em 1899 ele tocava fora de hora.", "Entre na foto da plataforma e toque na igreja. O sino toca: longo, curto, curto, longo."],
	"apito": ["\"O apito repete o sino da matriz.\"", "Com o apito na mão, toque nos trilhos da plataforma, em 1924.", "Apite longo, curto, curto, longo."],
	"c1_coroa": ["Flores de velório guardam mais do que saudade.", "Olhe de perto a coroa de flores.", "Na coroa, toque em Pegar a medalha."],
	"c1_aparador": ["O aparador do espelho tem uma fechadura de flores.", "Na plaquinha do aparador: \"Saudades eternas\". A mesma frase está na fita da coroa, e o cartão da coroa diz a flor de cada um.", "Gire para Lírio, Cravo e Rosa: Ester, Augusto e Celeste, na ordem da fita."],
	"c1_fosforos": ["O salão está escuro demais. Onde se guardam fósforos numa casa assim?", "A gaveta de cima da cômoda tem uma fechadura miúda.", "Use a chavinha do aparador na gaveta de cima da cômoda."],
	"c1_velas": ["Sem luz, a câmera não guarda nada.", "Selecione os fósforos no inventário.", "Com os fósforos selecionados, toque no castiçal."],
	"c1_espelho": ["Ela pediu para não descobrir o espelho. Em 1899 ninguém pediu nada.", "Fotografe o espelho, revele e entre na foto.", "Em 1899, toque no espelho e leia o que está escrito no reflexo."],
	"c1_comoda": ["Números escritos ao contrário, vistos num espelho.", "No reflexo, lê-se 1408 — a data da tragédia: 14 de agosto.", "Na gaveta do meio da cômoda, use o código 1-4-0-8."],
	"c1_corda": ["O relógio grande está sem corda há 25 anos.", "Fotografe a parede dos relógios e entre na foto.", "Em 1899, toque no relógio de pêndulo e pegue a chave de corda."],
	"c1_pendulo": ["Na base do relógio: \"Marque a hora oficial.\"", "A hora oficial está num documento assinado pelo filho.", "Dê corda no pêndulo e acerte os ponteiros em 2h40."],
	"c1_caixao": ["Três medalhas, três encaixes.", "Selecione uma medalha e toque no caixão. Repita com as outras.", "Use as medalhas da torre, da muleta e do sol no fecho do caixão."],
	"c1_porta": ["Passos atrás da porta trancada. Em 1899, ela estava aberta.", "Entre na foto do espelho e olhe a porta de perto.", "Pegue a chave na fechadura em 1899 e use-a na porta de 1924."],
	"c2_receita": ["Augusto anotava tudo. Falta uma página no receituário do balcão.", "Procure na bancada de Augusto.", "Pegue a página arrancada sobre a bancada, no laboratório."],
	"c2_herbario": ["O cadeado do armário pede letras, não números.", "A receita dá as ervas em português; o armário fala latim. O herbário de 1899 traduz.", "As iniciais em latim, na ordem da receita: L-E-T-E."],
	"c2_balanca": ["A balança espera o peso certo do frasco escuro.", "Em 1924 o rótulo apodreceu. Em 1899 ele era novo.", "Ponha 20, 10, 5 e 2 gramas: 37 gr."],
	"c2_escrivaninha": ["Uma gavetinha se abriu na base da balança.", "A chave tem uma etiqueta: \"Escr.\".", "Use a chave na escrivaninha do laboratório."],
	"c2_dose": ["A receita diz: \"A dose, pela idade.\"", "Augusto anotava as doses. Em 1899, o livro dele estava aberto na bancada.", "Fotografe a bancada, entre na foto e leia o livro de registro: três colheres."],
	"c2_cha": ["Está tudo aqui para refazer o chá.", "Ponha a mão de pilão no almofariz e moa as ervas do armário na ordem da receita.", "Lactuca, Erythrina, Tilia, Eschscholzia — três colheres."],
	"c3_tesoura": ["Uma costureira nunca guarda a tesoura longe da mesa.", "Procure no cesto de costura, sobre a mesa da máquina.", "Toque no cesto e pegue a tesoura."],
	"c3_molde": ["Celeste repete os próprios hábitos. Em 1899, ela deixava tudo anotado no papel.", "Na parede do manequim ficou a marca de um molde. Fotografe o manequim e entre na foto.", "Em 1899, toque no molde pregado ao lado do manequim e leia a margem."],
	"c3_bolso": ["O molde diz onde Celeste sempre põe o bolso secreto.", "\"Do lado do coração de quem veste.\" O manequim está de frente para você: o lado dele é o contrário do seu.", "Com a tesoura, descosture o peito, à sua direita."],
	"c3_dechado": ["Os carretéis precisam conversar com os desenhos da tampa.", "O dechado da parede perdeu as etiquetas. Em 1899, elas ainda estavam lá.", "Fotografe o manto dos nomes, entre na foto e leia o dechado: cada motivo tem a sua linha."],
	"c3_carreteis": ["Lua, flor, pássaro, folha, estrela: cada desenho tem a sua cor.", "Pelo dechado: lua = marfim, flor = carmim, pássaro = amarelo, folha = musgo, estrela = anil.", "Ponha na caixa: marfim, carmim, amarelo, musgo e anil."],
	"c3_bau": ["Uma chave redonda para uma fechadura redonda.", "O baú fica aos pés do manto.", "Selecione a chave do baú e toque no baú."],
	"c3_manto": ["Celeste não fala. Ela borda — e a linha amarela é a voz dela.", "No manto, algumas letras dos nomes são amarelas. Leia só essas, na ordem.", "As letras amarelas dizem: SOB A MESA."],
	"c3_menina": ["\"Sob a mesa.\" Mas qual mesa, e quando?", "Debaixo da mesa de 1924 só há riscos de unha. Em 1899, havia alguém ali.", "Fotografe a mesa da máquina, entre na foto e toque embaixo da toalha."],
	"c4_porta": ["A chave está na fechadura, do lado errado.", "Algo fino empurra a chave; algo largo, passado por baixo da porta, a recebe.", "Folheto sob a porta, apagador de velas na fechadura, depois toque na porta para puxar o folheto."],
	"c4_tabela": ["Os sinos desta casa não tocam há 25 anos. Em 1899 havia regras para eles.", "Fotografe o campanário, revele e entre na foto.", "Em 1899, leia a tabela de sinais na parede do campanário."],
	"c4_cordas": ["Três cordas, três sinos. Qual é qual?", "Olhe a viga de perto e siga cada corda até o seu sino.", "Esquerda: grande. Meio: pequeno. Direita: médio."],
	"c4_dobre": ["Ninguém dobrou os sinos por eles.", "O grande conta as dezenas, o pequeno as unidades, o médio fecha. Quantos morreram? Está no caderno.", "Grande, grande, grande, pequeno, médio."],
	"c4_mineiro": ["O mineiro de madeira ao pé do altar está incompleto.", "Em 1899 ele estava inteiro. Compare com as partes soltas ao pé da parede.", "Cabeça do sino, braço erguendo a picareta, perna com a botina remendada."],
	"c4_exvoto": ["A parede dos milagres mudou em 25 anos.", "Compare a parede de hoje com a da foto de 1899.", "Veja a parede em 1899: a boneca de madeira não estava lá. Pegue-a em 1924."],
	"c4_batismo": ["\"Nascida no dia da santa.\" Que dia é esse?", "A tabela de sinais diz a festa de Santa Bárbara. O bilhete do prólogo diz a idade de Lúcia em 1899.", "No Livro de Batismos, abra dezembro de 1891."],
	"c4_voz": ["Em 1899, o confessionário não estava vazio.", "Fotografe o confessionário, revele e entre na foto.", "Em 1899, toque na cortina do penitente."],
	"c4_exame": ["A gaveta do genuflexório pede um exame de consciência.", "Você ouviu as culpas dele em 1899. \"O que ele fez, não o que desejou.\"", "Abas V, VII e VIII."],
	"c4_tombo": ["O Livro de Tombo está fechado por um fecho de latão.", "A chave saiu da gaveta do genuflexório.", "Use a chave do fecho na estante do campanário e leia a página de 15 de agosto de 1899."],
	"c4_portinhola": ["A portinhola do padre tem uma fechadura em forma de cruz.", "A chave saiu do peito do mineiro de madeira.", "Use a chave da cruz na portinhola e pegue a grade."],
	"c4_grade": ["\"O que ouvi pela grade, só pela grade se lê.\"", "Ponha a grade sobre a página do Livro de Tombo.", "Gire até a cruz de duas travessas ficar em cima, como a da página."],
	"c4_cruz": ["Há quatro cruzes nesta capela.", "A grade tem a marca do padre: uma cruz de duas travessas.", "Toque na cruz de duas travessas, no alto do confessionário."],
	"c2_frascos": ["Augusto separava os venenos pelo vidro, não pelo rótulo.", "A tabela de vidros na parede do balcão diz o relevo de cada uso. Em 1924 ela está mofada; em 1899, nova.", "Em 1899, leia a tabela de vidros. Depois, na bandeja de frascos, toque no que tem caneluras e losangos: o oitavo."],
	"c2_tinta": ["O verso do bilhete parece em branco, mas cheira a limão.", "Sumo de limão só aparece com calor. Em 1899, algo ferve na bancada de Augusto.", "Entre na foto da bancada e use o bilhete no alambique."],
	"c5_pe_de_cabra": ["A boca da mina foi pregada. Preciso de ferro.", "O vagonete tombado ainda tem ferramentas.", "Toque no vagonete tombado e pegue o pé de cabra."],
	"c5_tabuas": ["Tábuas velhas, pregos velhos.", "Selecione o pé de cabra no inventário.", "Use o pé de cabra nas tábuas da boca da mina."],
	"c5_grade": ["Alguém esteve aqui antes de mim. A linha amarela é a voz dela.", "A linha entra pela grade. O que há na outra ponta?", "Toque na grade para puxar a linha amarela; depois use a chave no cadeado."],
	"c5_carbureto": ["Sem luz, não dou dez passos lá dentro.", "A lata de carbureto de hoje virou pó. Em 1899 ela era nova.", "Fotografe o escritório, entre na foto e pegue o carbureto na prateleira."],
	"c5_lamparina": ["A lamparina precisa de carbureto, de água e de uma ordem.", "O regulamento da guarita, em 1899, explica. A água fica sempre por cima.", "Com a lamparina, toque na bica: carbureto embaixo, água em cima, abrir o gotejador, riscar a pederneira."],
	"c5_chapa": ["Celeste bordou: \"Conte as chapas.\"", "A escala da noite, no livro de ponto de 1899, tem 30 chapas. No quadro de hoje há 31 ganchos vazios.", "O gancho 14 está vazio e não está na escala. Toque nele no quadro da guarita."],
	"c5_auditoria": ["Uma perita confere o saldo antes de tudo.", "No livro do paiol de 1899, confira linha a linha: saldo anterior menos a saída.", "A linha de 14/08, 2h45: saíram 12 cartuchos e o saldo continuou 36."],
	"c5_pavio": ["\"Acertar pela hora do último fogo.\"", "O rótulo do rolo diz quanto o pavio queima por minuto; o paiol diz quantos metros saíram; os relógios dizem a hora da explosão.", "8,5 metros a 2 minutos por metro: 17 minutos antes das 3h17. Acerte o relógio do escritório em 3h00."],
	"c5_clausula": ["Uma apólice paga o que promete, e só isso.", "Leia o que a apólice exclui e o que o coronel confessou na carta.", "Na gaveta da mesa, marque a cláusula IV: sinistro provocado pelo segurado ou a seu mando."],
	"c5_boca": ["A galeria nova não tinha uma só entrada.", "O mapa de 1899 mostra uma travessa. Com a lamparina acesa, veja para onde a chama se deita.", "A segunda boca da esquerda, a Galeria II: use o pé de cabra nas tábuas."],
	"c5_chapas": ["Do outro lado da travessa, alguém bateu na parede por dentro.", "Olhe o chão diante da alvenaria quebrada.", "Na travessa da Galeria II, toque em Pegar a chapa 14."],
	"c5_casaco": ["Na noite de 1899, um casaco ficou num prego da galeria.", "Ele bateu o cartão 14 e entrou sem o casaco.", "Na foto da galeria, toque no casaco e leia o bilhete do bolso."],
	"c5_lembranca": ["Em 1899, o pavio já foi aceso e queima por dentro, sem chama.", "Eu sei a hora, sei quem entrou e onde eles ficaram. Falta lembrar.", "Na foto da galeria, toque no pavio e tente puxá-lo."],
	"e_caixa": ["Em cima do banco da cocheira há uma caixa de lata com cadeado.", "Na tampa: \"A hora que não esqueço.\" Que hora ninguém desta história esquece?", "O pavio foi aceso às 3h00. Abra a caixa com 3-0-0."],
	"e_chapeu": ["O chapéu do prego da cocheira tem dono.", "Em 1899, a cocheira tinha quatro chapéus, cada um sobre uma plaquinha. Fotografe a cocheira e entre na foto.", "Olhe o chapéu do prego, em 1924. Depois, em 1899, toque nos chapéus: o de feltro amassado, de aba virada e com a pena, é de \"D. Ramos\"."],
	"e_cocheiro": ["O cocheiro não quer conversa. Talvez mude de ideia diante de um papel.", "Agora sei quem ele foi em 1899. Mostre a ele o que estava na caixa.", "Com o vale na mão, toque na carruagem, em 1924."],
	"e_gotas": ["O quarto do coronel guarda o remédio da última noite.", "Olhe a mesinha ao lado da cama.", "Toque no vidro da mesinha e leia o rótulo de Augusto."],
	"e_relogio": ["Todos os relógios parados desta casa marcam 3h17, menos um.", "O rótulo diz 2h40, e 2h40 é a hora do atestado. No verso do atestado: \"Os relógios não mentem.\"", "Acerte o relógio do quarto em 3h17."],
	"e_portao": ["A chave do bilhete de Ester tem fita de luto.", "Na cocheira há um portão trancado, com a torre do poço do outro lado.", "Use a chave do portão no portão da cocheira."],
	"e_sinais": ["O sarilho do poço tinha regras de uso.", "Em 1899, uma placa nova estava pregada no poste do sino. Fotografe o poço e entre na foto.", "Em 1899, toque na placa do poste do sarilho e leia os sinais."],
	"e_gaiola": ["A gaiola de descer está presa lá no alto.", "O sarilho precisa da manivela que Damião guardou e dos sinais da placa.", "Com a manivela, toque no sarilho: 1 batida, soltar a trava, 3 batidas, girar a manivela, frear."],
	"e_livro": ["O ouro da galeria nova ia para algum lugar.", "Em 1899, a escrivaninha do quarto estava aberta, com uma balança. Fotografe o quarto e entre na foto.", "Em 1899, toque no livro aberto na escrivaninha do coronel."],
	"e_relatorio": ["O relatório da perícia ainda está em branco.", "Ele pede três nomes. Uma escrivaninha ajuda a escrever.", "Com o relatório na mão, toque na escrivaninha do quarto: Joaquim, Damião, Augusto."],
	"e_passaro": ["Algo vive dentro da gaiola do poço.", "O relatório está assinado. Falta abrir uma portinhola.", "No poço, toque na gaiola que desceu."],
	"fim": ["Bem-te-vi! Escute...", "Bem-te-vi! Alguém está vindo.", "Bem-te-vi! Não há mais nada aqui."],
}

const CREDITS := [
	"BENTEVI — O pássaro viu tudo",
	"Uma produção Bentevi Apps.",
	"Roteiro e programação: Bentevi Apps com Claude.",
	"Música e efeitos sonoros gerados com inteligência artificial (ElevenLabs).",
	"Arte gerada com inteligência artificial (Nano Banana).",
	"Fonte: Crimson Text (SIL Open Font License).",
	"Fonte para chinês, japonês e coreano: Noto Serif CJK (SIL Open Font License).",
	"Feito com o motor Godot.",
	"Em memória dos trabalhadores das minas de Minas Gerais.",
]

## Outros jogos da Bentevi Apps, na tela "Mais jogos" do menu principal. Situação conferida em
## 26/12/2026; o mesmo conteúdo está na Quitanda Zen e na Rota (feira-viva) e em src/jogos.js da
## Vertente, da Cobertura e da Correnteza: ao mudar aqui, mude lá. Ícones em assets/art/jogos/.
const OTHER_GAMES := [
	{"id": "quitanda_zen", "name": "Quitanda Zen", "status": "Na Google Play", "url": "https://play.google.com/store/apps/details?id=com.feiraviva.quitanda",
		"text": "Junte frutas, queijos e temperos numa viagem calma pelas feiras do Brasil."},
	{"id": "vertente", "name": "Vertente", "status": "Em desenvolvimento",
		"text": "Lógica com água: erga o relevo e deixe a água contar se você acertou."},
	{"id": "cobertura", "name": "Cobertura", "status": "Em desenvolvimento",
		"text": "Lógica com antenas: ache cada uma pelo sinal que chega aos prédios."},
	{"id": "correnteza", "name": "Correnteza", "status": "Em desenvolvimento",
		"text": "Lógica com setas: descubra a corrente e leve o barquinho até a saída."},
	{"id": "lume", "name": "Lume: o Canto Perdido", "status": "Em desenvolvimento",
		"text": "Aventura de exploração num mundo grande, cheio de caminhos escondidos."},
	{"id": "ler_brincando", "name": "Ler Brincando", "status": "Em teste",
		"text": "Para crianças que estão aprendendo a ler: letras, sílabas e palavras."},
]


static func item_name(id: String) -> String:
	return I18n.t(ITEMS.get(id, {}).get("name", id))


## Nome curto para o espaço do inventário quando o item ainda não tem ícone.
static func item_short(id: String) -> String:
	return I18n.t(ITEMS.get(id, {}).get("short", ITEMS.get(id, {}).get("name", id)))


static func item_desc(id: String) -> String:
	return I18n.t(ITEMS.get(id, {}).get("desc", ""))


static func item_back(id: String) -> String:
	return I18n.t(ITEMS.get(id, {}).get("back", ""))


static func is_document(id: String) -> bool:
	return ITEMS.get(id, {}).get("doc", false)


static func view_title(view: String) -> String:
	return I18n.t(VIEWS.get(view, {}).get("title", view))


static func chapter_title(chapter: int) -> String:
	return I18n.t(CHAPTERS.get(chapter, {}).get("title", ""))


## gs (opcional): com ele, some o ponto cujo "unless" está marcado.
static func hotspots_for(view: String, era: int, gs = null) -> Array:
	var result: Array = []
	for h in Hotspots.HOTSPOTS.get(view, []):
		if h.has("only") and h["only"] != era:
			continue
		if gs != null and h.has("unless") and gs.has_flag(h["unless"]):
			continue
		result.append(h)
	return result


## Texto que explica por que a vista está trancada, ou "" se ela está livre.
static func view_lock(gs, view: String) -> String:
	if not VIEW_LOCKS.has(view) or gs.has_flag(VIEW_LOCKS[view][0]):
		return ""
	return VIEW_LOCKS[view][1]


static func can_use_on(item: String, target: String) -> bool:
	return ITEM_TARGETS.get(item, []).has(target)
