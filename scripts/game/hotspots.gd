extends RefCounted
## Áreas de toque, variantes de arte e efeitos por estado.
## Coordenadas em pixels da tela de referência 1920x1080, sobre a arte da cena.
## shape ("rect", "circle", "bird") só afeta a arte provisória.
## only: o ponto só existe nesse ano. unless: some quando a marca está ativa (o objeto
## saiu da arte). Itens posteriores ficam por cima dos anteriores.

const HOTSPOTS := {
	"bilheteria": [
		{"id": "janela", "label": "Janela", "rect": Rect2(127, 29, 214, 482), "shape": "rect"},
		{"id": "quadro", "label": "Retrato", "rect": Rect2(1004, 89, 225, 175), "shape": "rect"},
		{"id": "fogao", "label": "Fogão", "rect": Rect2(1564, 72, 356, 844), "shape": "rect"},
		{"id": "escaninhos", "label": "Escaninhos", "rect": Rect2(790, 362, 560, 166), "shape": "rect"},
		{"id": "gaveta", "label": "Gaveta", "rect": Rect2(1048, 566, 340, 121), "shape": "rect", "only": 1924},
		{"id": "gaveta", "label": "Gaveta", "rect": Rect2(993, 500, 406, 192), "shape": "rect", "only": 1899},
		{"id": "mala", "label": "Mala", "rect": Rect2(50, 763, 576, 154), "shape": "rect", "only": 1924},
		{"id": "nome_peitoril", "label": "", "rect": Rect2(116, 505, 252, 66), "shape": "hidden", "only": 1924},
		# Nome na portinhola de baixo (cinzeiro): a de cima, aberta, fica livre para o telegrama.
		{"id": "nome_fogao", "label": "", "rect": Rect2(1590, 840, 140, 80), "shape": "hidden", "only": 1899},
		# 1899: o telegrama no fogo fica à esquerda do fogão (porta aberta). Por cima de tudo, para o toque
		# na carta abrir o fogão, e não o nome escondido.
		{"id": "fogao", "label": "Fogão", "rect": Rect2(1495, 615, 215, 195), "shape": "rect", "only": 1899},
	],
	"estacao": [
		{"id": "igreja", "label": "Igreja", "rect": Rect2(255, 255, 168, 190), "shape": "rect"},
		{"id": "relogio", "label": "", "rect": Rect2(802, 210, 335, 324), "shape": "circle"},
		{"id": "passaro", "label": "", "rect": Rect2(920, 48, 117, 95), "shape": "bird", "only": 1924},
		{"id": "casinha", "label": "Bilheteria", "rect": Rect2(1328, 221, 581, 671), "shape": "rect"},
		{"id": "banco", "label": "Banco", "rect": Rect2(847, 680, 302, 235), "shape": "rect"},
		{"id": "trilhos", "label": "Trilhos", "rect": Rect2(340, 690, 440, 225), "shape": "rect", "only": 1924},
		{"id": "nome_cerca", "label": "", "rect": Rect2(0, 624, 335, 145), "shape": "hidden", "only": 1924},
		{"id": "nome_portinha", "label": "", "rect": Rect2(1658, 557, 168, 313), "shape": "hidden", "only": 1899},
	],
	"salao": [
		{"id": "janela", "label": "Janela", "rect": Rect2(1000, 60, 400, 470), "shape": "rect"},
		{"id": "gaiola", "label": "Gaiola", "rect": Rect2(690, 270, 200, 260), "shape": "rect"},
		{"id": "coroa", "label": "Coroa de flores", "rect": Rect2(120, 170, 460, 570), "shape": "circle", "only": 1924},
		{"id": "caixao", "label": "Caixão", "rect": Rect2(600, 610, 880, 210), "shape": "rect", "only": 1924},
		{"id": "mesa", "label": "Mesa posta", "rect": Rect2(560, 580, 1090, 180), "shape": "rect", "only": 1899},
		{"id": "castical", "label": "Castiçal", "rect": Rect2(1510, 260, 250, 620), "shape": "rect"},
		{"id": "nome_cavalete", "label": "", "rect": Rect2(690, 820, 200, 60), "shape": "hidden", "only": 1924},
		{"id": "nome_toalha", "label": "", "rect": Rect2(1450, 650, 160, 70), "shape": "hidden", "only": 1899},
	],
	"relogios": [
		{"id": "parede", "label": "Cinco relógios", "rect": Rect2(501, 81, 797, 470), "shape": "rect"},
		{"id": "pendulo", "label": "Relógio de pêndulo", "rect": Rect2(1386, 26, 404, 885), "shape": "rect", "only": 1924},
		{"id": "pendulo", "label": "Relógio de pêndulo", "rect": Rect2(1386, 26, 448, 885), "shape": "rect", "only": 1899},
		{"id": "gaveta_cima", "label": "Gaveta de cima", "rect": Rect2(86, 643, 459, 98), "shape": "rect"},
		{"id": "gaveta_meio", "label": "Gaveta do meio", "rect": Rect2(86, 752, 459, 98), "shape": "rect"},
		{"id": "gaveta_baixo", "label": "Gaveta de baixo", "rect": Rect2(86, 857, 459, 63), "shape": "rect"},
	],
	"espelho": [
		{"id": "retrato", "label": "Retrato", "rect": Rect2(170, 155, 290, 375), "shape": "rect"},
		{"id": "espelho", "label": "Espelho", "rect": Rect2(620, 40, 475, 550), "shape": "rect"},
		{"id": "aparador", "label": "Aparador", "rect": Rect2(470, 615, 785, 265), "shape": "rect"},
		# Desde a 0.7.7 a porta aberta é um remendo só da porta: o recado continua na arte até ser pego.
		{"id": "bilhete_ester", "label": "Recado", "rect": Rect2(780, 600, 140, 70), "shape": "rect", "only": 1924},
		{"id": "porta", "label": "Porta", "rect": Rect2(1320, 110, 460, 770), "shape": "rect"},
	],
	# Capítulo 2: medido sobre a arte da 0.5.1 (as cenas de 1899 têm o mesmo enquadramento).
	"balcao": [
		{"id": "frascos", "label": "Frascos", "rect": Rect2(0, 20, 620, 600), "shape": "rect"},
		# 0.8.0: o nome desceu para a frente do balcão; a bandeja de frascos ocupa o tampo.
		{"id": "nome_balcao", "label": "", "rect": Rect2(100, 720, 450, 112), "shape": "hidden", "only": 1924},
		{"id": "bandeja", "label": "Bandeja de frascos", "rect": Rect2(60, 570, 525, 140), "shape": "rect"},
		{"id": "tabela_vidros", "label": "Tabela de vidros", "rect": Rect2(1040, 115, 420, 400), "shape": "rect"},
		{"id": "balanca", "label": "Balança", "rect": Rect2(630, 320, 450, 400), "shape": "rect"},
		{"id": "receituario", "label": "Receituário", "rect": Rect2(1030, 650, 470, 230), "shape": "rect"},
		{"id": "porta_corredor", "label": "Porta", "rect": Rect2(1650, 50, 230, 870), "shape": "rect"},
	],
	"herbario": [
		{"id": "janela", "label": "Janela", "rect": Rect2(60, 0, 310, 800), "shape": "rect"},
		{"id": "armario", "label": "Armário de gavetinhas", "rect": Rect2(460, 20, 1460, 880), "shape": "rect"},
		{"id": "nome_herbario", "label": "", "rect": Rect2(500, 50, 140, 90), "shape": "hidden", "only": 1899},
		{"id": "herbario_livro", "label": "Herbário", "rect": Rect2(1380, 480, 540, 340), "shape": "rect"},
	],
	"laboratorio": [
		{"id": "escrivaninha", "label": "Escrivaninha", "rect": Rect2(0, 390, 690, 530), "shape": "rect"},
		{"id": "nome_laboratorio", "label": "", "rect": Rect2(820, 160, 420, 180), "shape": "hidden", "only": 1924},
		{"id": "alambique", "label": "Alambique", "rect": Rect2(1420, 80, 500, 520), "shape": "rect"},
		{"id": "almofariz", "label": "Almofariz", "rect": Rect2(780, 380, 200, 220), "shape": "rect"},
		{"id": "receita", "label": "Papel", "rect": Rect2(1040, 520, 290, 110), "shape": "rect", "only": 1924},
		{"id": "registro", "label": "Livro de registro", "rect": Rect2(1110, 505, 330, 120), "shape": "rect", "only": 1899},
		{"id": "xicara", "label": "Xícara", "rect": Rect2(980, 470, 140, 120), "shape": "circle", "only": 1899},
		# 0.8.0: limão e pena ao lado do alambique (por cima dele).
		{"id": "limao", "label": "Limão", "rect": Rect2(1525, 465, 85, 100), "shape": "circle", "only": 1899},
	],
	# Capítulo 3: medido sobre a arte da 0.6.1 (as cenas de 1899 e as variantes foram alinhadas à de 1924).
	# Pontos de nome com 112 px de altura (≈ 48 dp), como os botões.
	"costura": [
		{"id": "janela", "label": "Janela", "rect": Rect2(700, 0, 520, 400), "shape": "rect"},
		{"id": "maquina", "label": "Máquina de costura", "rect": Rect2(40, 200, 730, 720), "shape": "rect"},
		{"id": "nome_maquina", "label": "", "rect": Rect2(310, 640, 170, 112), "shape": "hidden", "only": 1924},
		{"id": "nome_pedal", "label": "", "rect": Rect2(480, 620, 190, 112), "shape": "hidden", "only": 1899},
		{"id": "sob_mesa", "label": "Toalha da mesa", "rect": Rect2(960, 580, 960, 340), "shape": "rect"},
		{"id": "caixa_carreteis", "label": "Caixa de carretéis", "rect": Rect2(1180, 430, 310, 140), "shape": "rect"},
		{"id": "cesto", "label": "Cesto", "rect": Rect2(1530, 270, 330, 230), "shape": "circle"},
	],
	"manequim": [
		{"id": "molde", "label": "Molde", "rect": Rect2(200, 110, 430, 490), "shape": "rect"},
		{"id": "nome_molde", "label": "", "rect": Rect2(220, 480, 400, 112), "shape": "hidden", "only": 1899},
		{"id": "manequim", "label": "Manequim", "rect": Rect2(790, 70, 350, 850), "shape": "rect"},
		{"id": "gaveteiro", "label": "Gaveteiro", "rect": Rect2(1330, 560, 590, 360), "shape": "rect"},
	],
	"bastidor": [
		{"id": "dechado", "label": "Dechado", "rect": Rect2(115, 115, 280, 400), "shape": "rect"},
		{"id": "manto", "label": "Manto", "rect": Rect2(560, 140, 860, 600), "shape": "rect"},
		{"id": "bau", "label": "Baú", "rect": Rect2(60, 720, 500, 200), "shape": "rect"},
		{"id": "cadeira", "label": "Cadeira", "rect": Rect2(1340, 430, 540, 490), "shape": "rect"},
		{"id": "nome_cadeira", "label": "", "rect": Rect2(1380, 740, 300, 112), "shape": "hidden", "only": 1924},
	],
	# Capítulo 4: medido sobre a arte da 0.7.1 (as cenas de 1899 e as variantes foram alinhadas à de 1924).
	"nave": [
		{"id": "parede_milagres", "label": "Parede dos milagres", "rect": Rect2(60, 90, 540, 600), "shape": "rect"},
		{"id": "nome_perna", "label": "", "rect": Rect2(425, 600, 130, 112), "shape": "hidden", "only": 1924},
		{"id": "bancos", "label": "Bancos", "rect": Rect2(0, 700, 760, 220), "shape": "rect"},
		{"id": "castical_nave", "label": "Castiçal", "rect": Rect2(740, 270, 185, 640), "shape": "rect"},
		{"id": "cruz_altar", "label": "Cruz", "rect": Rect2(1150, 85, 135, 175), "shape": "rect"},
		{"id": "santa", "label": "Santa Bárbara", "rect": Rect2(1100, 280, 250, 310), "shape": "rect"},
		{"id": "nome_vela", "label": "", "rect": Rect2(1120, 545, 140, 112), "shape": "hidden", "only": 1899},
		{"id": "mineiro", "label": "Mineiro de madeira", "rect": Rect2(1215, 590, 290, 330), "shape": "rect"},
		{"id": "tabua_votiva", "label": "Tábua votiva", "rect": Rect2(1465, 185, 190, 270), "shape": "rect"},
		# A pia fica quase toda atrás da barra de inventário: o toque pega a borda e a parede acima.
		{"id": "pia", "label": "Pia", "rect": Rect2(1500, 800, 330, 120), "shape": "rect"},
		{"id": "porta_campanario", "label": "Porta", "rect": Rect2(1730, 100, 190, 740), "shape": "rect"},
		# Com a porta aberta (1899, e 1924 depois do campanário) a cruz pintada fica virada para dentro, fora da vista.
		{"id": "cruz_tau", "label": "", "rect": Rect2(1805, 250, 115, 225), "shape": "rect", "only": 1924, "unless": "campanario_aberto"},
	],
	"coro": [
		{"id": "tabela", "label": "Tabela de sinais", "rect": Rect2(100, 90, 390, 810), "shape": "rect"},
		{"id": "viga", "label": "Viga", "rect": Rect2(630, 0, 840, 300), "shape": "rect"},
		{"id": "cordas", "label": "Cordas", "rect": Rect2(760, 310, 500, 610), "shape": "rect"},
		{"id": "estante", "label": "Livro de Tombo", "rect": Rect2(1310, 500, 520, 420), "shape": "rect"},
		{"id": "escada", "label": "Escada", "rect": Rect2(1480, 40, 440, 440), "shape": "rect"},
		{"id": "nome_corrimao", "label": "", "rect": Rect2(1600, 150, 240, 112), "shape": "hidden", "only": 1924},
	],
	"confessionario": [
		{"id": "comoda_paramentos", "label": "Cômoda", "rect": Rect2(0, 600, 550, 320), "shape": "rect"},
		{"id": "cortina", "label": "Cortina", "rect": Rect2(720, 320, 215, 600), "shape": "rect"},
		{"id": "portinhola", "label": "Portinhola", "rect": Rect2(1000, 320, 210, 600), "shape": "rect"},
		{"id": "cruz_lorena", "label": "Cruz", "rect": Rect2(890, 40, 140, 170), "shape": "rect"},
		# Começa depois da portinhola aberta (que vai até x 1420), para os toques não se misturarem.
		{"id": "genuflexorio", "label": "Genuflexório", "rect": Rect2(1420, 595, 460, 325), "shape": "rect"},
		{"id": "nome_proclamas", "label": "Proclamas", "rect": Rect2(1500, 205, 225, 300), "shape": "rect", "only": 1899},
	],
	# Capítulo 5 (0.8.0): medido sobre a arte recebida; variantes alinhadas à base (tools/preparar_arte_cap5.py).
	# Nenhum ponto de nome fica por cima de objeto tocável (lição do fogão, 0.7.8).
	"bocamina": [
		{"id": "passaro", "label": "", "rect": Rect2(925, 35, 100, 75), "shape": "bird", "only": 1924},
		{"id": "vagonete", "label": "Vagonete", "rect": Rect2(190, 560, 430, 270), "shape": "rect", "only": 1924},
		{"id": "nome_vagonete", "label": "", "rect": Rect2(620, 690, 95, 112), "shape": "hidden", "only": 1924},
		{"id": "cavalo", "label": "Cavalo", "rect": Rect2(20, 390, 250, 360), "shape": "rect", "only": 1899},
		{"id": "nome_poste", "label": "", "rect": Rect2(270, 505, 60, 250), "shape": "hidden", "only": 1899},
		{"id": "vagonete", "label": "Vagonete", "rect": Rect2(335, 545, 370, 300), "shape": "rect", "only": 1899},
		{"id": "boca", "label": "Boca da mina", "rect": Rect2(760, 230, 470, 560), "shape": "rect"},
		{"id": "bica", "label": "Bica", "rect": Rect2(1160, 760, 440, 160), "shape": "rect"},
		{"id": "quadro", "label": "Quadro de chapas", "rect": Rect2(1570, 310, 175, 280), "shape": "rect", "only": 1924},
		{"id": "quadro", "label": "Quadro de chapas", "rect": Rect2(1570, 315, 120, 270), "shape": "rect", "only": 1899},
		{"id": "relogio_ponto", "label": "Relógio de ponto", "rect": Rect2(1745, 295, 105, 170), "shape": "circle", "only": 1924},
		{"id": "regulamento", "label": "Regulamento", "rect": Rect2(1690, 330, 100, 235), "shape": "rect", "only": 1899},
		{"id": "nome_banco", "label": "", "rect": Rect2(1640, 808, 160, 112), "shape": "hidden", "only": 1924},
	],
	"escritorio": [
		{"id": "lamparinas", "label": "Lamparinas", "rect": Rect2(30, 40, 440, 290), "shape": "rect"},
		{"id": "lata", "label": "Lata de carbureto", "rect": Rect2(60, 385, 185, 175), "shape": "rect"},
		{"id": "rolo_pavio", "label": "Rolo de pavio", "rect": Rect2(305, 470, 140, 185), "shape": "rect"},
		{"id": "mapa_parede", "label": "Mapa da mina", "rect": Rect2(560, 90, 480, 470), "shape": "rect"},
		{"id": "relogio_escritorio", "label": "Relógio", "rect": Rect2(1130, 100, 200, 330), "shape": "rect"},
		{"id": "nome_parede_escritorio", "label": "", "rect": Rect2(1340, 440, 110, 112), "shape": "hidden", "only": 1924},
		{"id": "janela", "label": "Janela", "rect": Rect2(1550, 30, 350, 570), "shape": "rect"},
		{"id": "chapeu", "label": "Chapéu", "rect": Rect2(985, 553, 175, 140), "shape": "rect", "only": 1899},
		{"id": "livro_ponto", "label": "Livro de ponto", "rect": Rect2(700, 725, 370, 95), "shape": "rect", "only": 1899},
		{"id": "mapa_mesa", "label": "Mapa", "rect": Rect2(1070, 693, 120, 90), "shape": "rect", "only": 1899},
		{"id": "livro_paiol", "label": "Livro do paiol", "rect": Rect2(1190, 690, 345, 100), "shape": "rect", "only": 1899},
		{"id": "gaveta_mesa", "label": "Gaveta", "rect": Rect2(1430, 770, 250, 140), "shape": "rect"},
	],
	"galeria": [
		{"id": "boca_1", "label": "Galeria I", "rect": Rect2(120, 170, 300, 450), "shape": "rect"},
		{"id": "boca_2", "label": "Galeria II", "rect": Rect2(560, 170, 320, 450), "shape": "rect"},
		{"id": "boca_3", "label": "Galeria III", "rect": Rect2(1010, 170, 300, 480), "shape": "rect"},
		{"id": "boca_4", "label": "Galeria nova", "rect": Rect2(1450, 190, 340, 470), "shape": "rect"},
		{"id": "nome_vagonete_galeria", "label": "", "rect": Rect2(0, 640, 190, 112), "shape": "hidden", "only": 1924},
		{"id": "casaco", "label": "Casaco", "rect": Rect2(1285, 370, 110, 230), "shape": "rect", "only": 1899},
		{"id": "nome_marmita", "label": "Marmita", "rect": Rect2(1300, 610, 85, 100), "shape": "rect", "only": 1899},
		{"id": "pavio", "label": "Pavio", "rect": Rect2(1000, 700, 640, 220), "shape": "rect", "only": 1899},
		{"id": "vagonete_galeria", "label": "Vagonete", "rect": Rect2(1660, 560, 260, 320), "shape": "rect", "only": 1899},
	],
	# Epílogo (0.9.0): medido sobre a arte gerada; 1899 é uma edição da base, no mesmo enquadramento.
	"cocheira": [
		{"id": "carruagem", "label": "Carruagem", "rect": Rect2(20, 300, 560, 480), "shape": "rect"},
		{"id": "nome_estribo", "label": "", "rect": Rect2(270, 830, 130, 70), "shape": "hidden", "only": 1924},
		{"id": "arreios", "label": "Arreios", "rect": Rect2(700, 350, 240, 380), "shape": "rect"},
		{"id": "chapeu_prego", "label": "Chapéu", "rect": Rect2(945, 340, 120, 160), "shape": "rect", "only": 1924},
		{"id": "chapeus", "label": "Chapéus", "rect": Rect2(790, 330, 300, 200), "shape": "rect", "only": 1899},
		{"id": "banco", "label": "Banco", "rect": Rect2(700, 760, 470, 115), "shape": "rect"},
		{"id": "caixa", "label": "Caixa de lata", "rect": Rect2(890, 700, 195, 120), "shape": "rect", "only": 1924},
		{"id": "cavalo_cocheira", "label": "Cavalo", "rect": Rect2(1120, 380, 290, 220), "shape": "rect"},
		{"id": "portao", "label": "Portão", "rect": Rect2(1560, 440, 270, 360), "shape": "rect"},
	],
	"quarto": [
		{"id": "cama", "label": "Cama", "rect": Rect2(230, 480, 620, 380), "shape": "rect"},
		{"id": "frasco", "label": "Mesinha", "rect": Rect2(30, 620, 190, 130), "shape": "rect"},
		{"id": "gaiola_quarto", "label": "Gaiola", "rect": Rect2(955, 230, 170, 265), "shape": "rect", "only": 1924},
		{"id": "nome_batente", "label": "", "rect": Rect2(1040, 600, 80, 180), "shape": "hidden", "only": 1899},
		{"id": "janela_quarto", "label": "Janela", "rect": Rect2(1180, 220, 230, 390), "shape": "rect"},
		{"id": "relogio_quarto", "label": "Relógio", "rect": Rect2(1600, 195, 165, 265), "shape": "rect"},
		{"id": "escrivaninha_quarto", "label": "Escrivaninha", "rect": Rect2(1480, 560, 380, 220), "shape": "rect", "only": 1924},
		{"id": "livro_ouro", "label": "Livro", "rect": Rect2(1480, 560, 380, 220), "shape": "rect", "only": 1899},
	],
	"poco": [
		{"id": "sarilho", "label": "Sarilho", "rect": Rect2(495, 700, 310, 215), "shape": "rect"},
		{"id": "placa_sarilho", "label": "Placa", "rect": Rect2(465, 640, 110, 85), "shape": "rect", "only": 1899},
		{"id": "poco", "label": "Poço", "rect": Rect2(940, 770, 480, 90), "shape": "rect"},
		{"id": "nome_mureta", "label": "", "rect": Rect2(880, 800, 150, 70), "shape": "hidden", "only": 1924},
		{"id": "nome_torre", "label": "", "rect": Rect2(1150, 650, 60, 120), "shape": "hidden", "only": 1899},
		# A gaiola desce pela torre até a boca do poço: um só ponto cobre o alto e o chão.
		{"id": "gaiola_poco", "label": "Gaiola", "rect": Rect2(990, 330, 180, 510), "shape": "rect"},
	],
}

## Arte alternativa quando algo muda na cena (ex.: item pego). Vale a primeira da
## lista cujas marcas (flag, ou todas de flags) estiverem ativas, sem a marca de unless,
## e cuja imagem existir; sem imagem, fica a arte base.
const ART_VARIANTS := [
	{"view": "bilheteria", "era": 1924, "flag": "gaveta_aberta", "art": "bilheteria_1924_gaveta_aberta"},
	{"view": "bilheteria", "era": 1924, "flag": "mala_aberta", "art": "bilheteria_1924_mala_aberta"},
	{"view": "bilheteria", "era": 1899, "flags": ["chave_pega", "telegrama_pego"], "art": "bilheteria_1899_sem_chave_sem_telegrama"},
	{"view": "bilheteria", "era": 1899, "flag": "chave_pega", "art": "bilheteria_1899_sem_chave"},
	{"view": "bilheteria", "era": 1899, "flag": "telegrama_pego", "art": "bilheteria_1899_sem_telegrama"},
	{"view": "estacao", "era": 1924, "flag": "carruagem_chamada", "art": "estacao_1924_carruagem"},
	{"view": "estacao", "era": 1899, "flag": "bilhete_pego", "art": "estacao_1899_sem_bilhete"},
	{"view": "salao", "era": 1924, "flag": "velas_acesas", "art": "salao_1924_velas"},
	{"view": "relogios", "era": 1899, "flag": "chave_corda_pega", "art": "relogios_1899_sem_chave"},
	{"view": "espelho", "era": 1899, "flag": "chave_porta_pega", "art": "espelho_1899_sem_chave"},
	{"view": "balcao", "era": 1924, "flag": "balanca_ok", "art": "balcao_1924_balanca"},
	{"view": "herbario", "era": 1924, "flag": "armario_aberto", "art": "herbario_1924_aberto"},
	# Mesa da máquina: a caixa só abre depois do bolso, que pede a tesoura; a imagem da caixa aberta já vem sem a tesoura.
	{"view": "costura", "era": 1924, "flag": "carreteis_ok", "art": "costura_1924_caixa_aberta"},
	{"view": "costura", "era": 1924, "flag": "tesoura_pega", "art": "costura_1924_sem_tesoura"},
	{"view": "manequim", "era": 1924, "flag": "bolso_aberto", "art": "manequim_1924_descosturado"},
	{"view": "bastidor", "era": 1924, "flag": "bau_aberto", "art": "bastidor_1924_bau_aberto"},
	# Capítulo 4: a nave e o campanário de 1924 usam remendos (ART_PATCHES), não variantes inteiras.
	{"view": "confessionario", "era": 1924, "flag": "nicho_aberto", "art": "confessionario_1924_nicho"},
	{"view": "confessionario", "era": 1924, "flag": "portinhola_aberta", "art": "confessionario_1924_portinhola"},
	# Capítulo 5: a boca muda numa ordem só (tábuas, depois a grade).
	{"view": "bocamina", "era": 1924, "flag": "grade_aberta", "art": "bocamina_1924_grade_aberta"},
	{"view": "bocamina", "era": 1924, "flag": "tabuas_soltas", "art": "bocamina_1924_sem_tabuas"},
	{"view": "escritorio", "era": 1924, "flag": "lamparina_pega", "art": "escritorio_1924_sem_lamparina"},
	{"view": "galeria", "era": 1924, "flag": "boca_certa", "art": "galeria_1924_galeria2"},
	# 0.10.2: a galeria escura é pintada (sem a lamparina, luz fria da entrada); a acesa é a base.
	{"view": "galeria", "era": 1924, "unless": "lamparina_acesa", "art": "galeria_1924_escura"},
	{"view": "poco", "era": 1924, "flag": "gaiola_desceu", "art": "poco_1924_gaiola_baixa"},
]

## Remendos: pedaços de arte desenhados sobre a cena quando a marca está ativa (0.7.5).
## Servem para mudanças que acontecem em qualquer ordem na mesma cena: cada uma vem de uma
## edição da base com só aquela mudança (tools/gerar_remendos.py), e todas se combinam.
## Ordem da lista = ordem de desenho (o de baixo primeiro). Sem a imagem, o remendo é ignorado.
## flag: aparece com a marca; unless: aparece enquanto a marca NÃO estiver ativa (algo que some).
const ART_PATCHES := [
	# Cap. 1 (0.7.7): antes eram imagens inteiras que supunham uma ordem (ex.: a gaveta do
	# código só depois da de cima), mas o jogador pode abrir em outra ordem.
	{"view": "salao", "era": 1924, "flag": "caixao_aberto", "patch": "salao_1924_caixao_aberto"},
	{"view": "relogios", "era": 1924, "flag": "fosforos_pegos", "patch": "relogios_1924_gaveta_cima"},
	{"view": "relogios", "era": 1924, "flag": "comoda_aberta", "patch": "relogios_1924_comoda_aberta"},
	{"view": "relogios", "era": 1924, "flag": "pendulo_aberto", "patch": "relogios_1924_pendulo_aberto"},
	# O remendo do aparador aberto traz o tampo com o recado: o "sem recado" vem depois, por cima dele.
	{"view": "espelho", "era": 1924, "flag": "aparador_aberto", "patch": "espelho_1924_aparador_aberto"},
	{"view": "espelho", "era": 1924, "flag": "recado_pego", "patch": "espelho_1924_sem_recado"},
	{"view": "espelho", "era": 1924, "flag": "porta_aberta", "patch": "espelho_1924_porta_aberta"},
	{"view": "laboratorio", "era": 1924, "flag": "receita_pega", "patch": "laboratorio_1924_sem_receita"},
	{"view": "laboratorio", "era": 1924, "flag": "escrivaninha_aberta", "patch": "laboratorio_1924_escrivaninha"},
	{"view": "laboratorio", "era": 1924, "flag": "pilao_no_lugar", "patch": "laboratorio_1924_pilao"},
	{"view": "nave", "era": 1924, "flag": "folheto_pego", "patch": "nave_1924_sem_folheto"},
	{"view": "nave", "era": 1924, "flag": "apagador_pego", "patch": "nave_1924_sem_apagador"},
	{"view": "nave", "era": 1924, "flag": "campanario_aberto", "patch": "nave_1924_campanario_aberto"},
	{"view": "nave", "era": 1924, "flag": "boneca_pega", "patch": "nave_1924_sem_boneca"},
	# Mineiro: cada peça encaixada aparece na hora; o montado (com o peito aberto) cobre tudo.
	{"view": "nave", "era": 1924, "flag": "cabeca_posta", "patch": "nave_1924_cabeca"},
	{"view": "nave", "era": 1924, "flag": "braco_posto", "patch": "nave_1924_braco"},
	{"view": "nave", "era": 1924, "flag": "perna_posta", "patch": "nave_1924_perna"},
	{"view": "nave", "era": 1924, "flag": "mineiro_montado", "patch": "nave_1924_peito_aberto"},
	# A perna da botina remendada pendurada na parede até ser encaixada (a base 129 veio sem ela; prompt 142).
	{"view": "nave", "era": 1924, "unless": "perna_posta", "patch": "nave_1924_perna_na_parede"},
	{"view": "coro", "era": 1924, "flag": "dobre_ok", "patch": "coro_1924_cabeca_caida"},
	{"view": "coro", "era": 1924, "flag": "tombo_aberto", "patch": "coro_1924_tombo_aberto"},
	# 0.8.0. Cap. 2: a tabela de vidros e a bandeja existem desde sempre (a cena antiga veio sem elas).
	{"view": "balcao", "era": 1924, "unless": "_nunca", "patch": "balcao_1924_tabela"},
	{"view": "balcao", "era": 1924, "unless": "_nunca", "patch": "balcao_1924_bandeja"},
	{"view": "balcao", "era": 1899, "unless": "_nunca", "patch": "balcao_1899_tabela"},
	{"view": "balcao", "era": 1899, "unless": "_nunca", "patch": "balcao_1899_bandeja"},
	{"view": "escritorio", "era": 1899, "flag": "carbureto_pego", "patch": "escritorio_1899_sem_carbureto"},
	# 0.9.1. Epílogo: a caixa e o portão da cocheira, e a gaiola aberta (sobre a gaiola baixa).
	{"view": "cocheira", "era": 1924, "flag": "caixa_aberta", "patch": "cocheira_1924_caixa_aberta"},
	{"view": "cocheira", "era": 1924, "flag": "portao_aberto", "patch": "cocheira_1924_portao_aberto"},
	{"view": "poco", "era": 1924, "flag": "passaro_solto", "patch": "poco_1924_gaiola_aberta"},
]

## Efeitos desenhados por cima da cena. flag = só com a marca; unless = só sem ela;
## painted = some quando a cena usa uma dessas variantes de arte ou remendos (o efeito já vem pintado nela).
## light_on / light_alpha (só "dark"): com uma dessas artes, o véu fica com essa opacidade (o padrão é 0,5).
const OVERLAYS := [
	{"view": "salao", "era": 1924, "unless": "velas_acesas", "type": "dark"},
	{"view": "salao", "era": 1924, "flag": "velas_acesas", "type": "glow", "painted": ["salao_1924_velas"],
		"points": [Vector2(1533, 330), Vector2(1580, 322), Vector2(1633, 288), Vector2(1693, 330), Vector2(1733, 325)]},
	{"view": "relogios", "era": 1924, "type": "wall_clocks"},
	{"view": "relogios", "era": 1899, "type": "wall_clocks"},
	{"view": "salao", "era": 1924, "flag": "caixao_aberto", "type": "open_coffin", "painted": ["salao_1924_caixao_aberto"], "rect": Rect2(620, 615, 840, 120)},
	# A arte do bastidor (0.6.5) traz o manto liso; os nomes são os mesmos do zoom.
	{"view": "bastidor", "era": 1924, "type": "mantle_names"},
	# Capítulo 5: a arte do relógio do escritório vem sem ponteiros; a galeria é escura sem a lamparina.
	{"view": "escritorio", "era": 1924, "type": "office_clock"},
	{"view": "escritorio", "era": 1899, "type": "office_clock"},
	# Com a arte escura pintada, só um véu leve, para os rabiscos dos nomes não brilharem no escuro.
	{"view": "galeria", "era": 1924, "unless": "lamparina_acesa", "type": "dark", "light_on": ["galeria_1924_escura"], "light_alpha": 0.25},
	{"view": "galeria", "era": 1899, "type": "plaques"},
	# Epílogo: o relógio do quarto vem sem ponteiros; em 1924 marca a hora oficial até ser acertado.
	{"view": "quarto", "era": 1924, "unless": "hora_morte", "type": "bedroom_clock", "time": [2, 40]},
	{"view": "quarto", "era": 1924, "flag": "hora_morte", "type": "bedroom_clock", "time": [3, 17]},
	{"view": "quarto", "era": 1899, "type": "bedroom_clock", "time": [2, 50]},
]

## Marcas dos nomes escondidos (0.8.1): a arte não traz o nome escrito, então o jogo desenha
## um rabisco curto no lugar, no material que o texto do achado descreve. Só uma pista de onde
## olhar: o nome continua legível só no caderno. id do ponto → centro, largura (px), tipo e
## ângulo (radianos). Tipos: "risco" (canivete, prego, gravado), "giz", "lapis", "bordado",
## "ferro" (marca a ferro quente). ink "claro" ou "escuro" escolhe a cor do bordado.
## Sem marca: nome_laboratorio (os rabiscos a lápis já vêm na arte), nome_vela (o cartãozinho
## aparece aos pés da santa) e os pontos com objeto
## visível (proclamas, marmita).
const NAME_MARKS := {
	"nome_peitoril": {"at": Vector2(255, 547), "w": 110, "kind": "risco", "angle": -0.06},
	"nome_fogao": {"at": Vector2(1658, 882), "w": 60, "kind": "risco", "angle": 0.0},
	"nome_cerca": {"at": Vector2(205, 702), "w": 90, "kind": "risco", "angle": -0.08},
	"nome_portinha": {"at": Vector2(1742, 690), "w": 100, "kind": "giz", "angle": -0.04},
	"nome_cavalete": {"at": Vector2(765, 836), "w": 62, "kind": "risco", "angle": 0.0},
	"nome_toalha": {"at": Vector2(1530, 709), "w": 90, "kind": "bordado", "angle": 0.0, "ink": "escuro"},
	"nome_balcao": {"at": Vector2(300, 775), "w": 120, "kind": "risco", "angle": 0.0},
	"nome_herbario": {"at": Vector2(563, 84), "w": 56, "kind": "lapis", "angle": 0.0},
	"nome_maquina": {"at": Vector2(400, 702), "w": 82, "kind": "risco", "angle": 0.0},
	"nome_pedal": {"at": Vector2(507, 690), "w": 56, "kind": "risco", "angle": -1.35},
	"nome_molde": {"at": Vector2(330, 576), "w": 110, "kind": "lapis", "angle": 0.0},
	"nome_cadeira": {"at": Vector2(1470, 800), "w": 100, "kind": "bordado", "angle": -0.05, "ink": "claro"},
	"nome_perna": {"at": Vector2(500, 688), "w": 48, "kind": "lapis", "angle": 0.2},
	"nome_corrimao": {"at": Vector2(1645, 205), "w": 70, "kind": "risco", "angle": 0.75},
	"nome_vagonete": {"at": Vector2(680, 745), "w": 42, "kind": "risco", "angle": -0.3},
	"nome_poste": {"at": Vector2(312, 640), "w": 72, "kind": "risco", "angle": -1.5708},
	"nome_banco": {"at": Vector2(1715, 852), "w": 80, "kind": "ferro", "angle": -0.03},
	"nome_parede_escritorio": {"at": Vector2(1420, 462), "w": 50, "kind": "giz", "angle": -0.05},
	"nome_vagonete_galeria": {"at": Vector2(62, 738), "w": 80, "kind": "giz", "angle": 0.0},
	"nome_estribo": {"at": Vector2(332, 864), "w": 70, "kind": "risco", "angle": -0.04},
	"nome_batente": {"at": Vector2(1075, 690), "w": 64, "kind": "lapis", "angle": -1.5708},
	"nome_torre": {"at": Vector2(1176, 712), "w": 70, "kind": "risco", "angle": -1.25},
	"nome_mureta": {"at": Vector2(955, 836), "w": 90, "kind": "risco", "angle": -0.05},
}

## Relógio de parede do escritório da mina: centro e raio do mostrador (base 1924 e 1899).
const OFFICE_CLOCK := Vector3(1227, 228, 58)
## Relógio de parede do quarto do coronel (epílogo): centro e raio do mostrador (1924 e 1899).
const BEDROOM_CLOCK := Vector3(1677, 277, 50)
## Placas das bocas em galeria_1899 (Galeria I, II, III). A galeria nova não tem placa.
const GALLERY_PLAQUES := [Rect2(190, 135, 185, 55), Rect2(635, 135, 175, 55), Rect2(1080, 145, 170, 50)]

## Relógios da cena "relogios" (iguais em 1924 e 1899): centro e raio do mostrador.
## A arte vem sem ponteiros (tools/apagar_ponteiros.py); o jogo desenha a hora de cada época.
## Ordem: Joaquim, Ester, Augusto, Celeste, "L." e, por último, o relógio de pêndulo.
const WALL_CLOCKS := [Vector3(598, 218, 41), Vector3(814, 333, 41), Vector3(1001, 168, 40), Vector3(1017, 453, 40), Vector3(1222, 306, 40)]
const GRANDFATHER_CLOCK := Vector3(1557, 240, 45)
## Plaquinha de latão sob cada relógio da parede (o nome só é legível no zoom).
const WALL_PLATES := [Rect2(533, 392, 130, 34), Rect2(749, 426, 130, 34), Rect2(936, 256, 130, 34), Rect2(952, 558, 130, 34), Rect2(1157, 426, 130, 34)]
## O zoom da parede é um recorte da própria cena: mesmos relógios, mesmos lugares.
const WALL_REGION := Rect2(440, 72, 935, 527)

## Área do vidro do espelho em espelho_1899 (usada no zoom do reflexo).
const MIRROR_GLASS := Rect2(720, 150, 275, 370)

## Vistas escuras demais para fotografar sem a marca indicada.
const PHOTO_NEEDS := {"salao": "velas_acesas", "galeria": "lamparina_acesa"}

## Horário no relógio da plataforma (arte provisória e zoom).
const CLOCK_TIME := {1924: [3, 17], 1899: [9, 40]}
