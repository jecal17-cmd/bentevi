extends RefCounted
## Regras do Capítulo 5 — A Mina da Aurora. 13 etapas, 7 puzzles de dedução, 3 ramos.
## Entrada: pé de cabra (vagonete) → tábuas · linha amarela de Celeste → chave + retalho → grade.
## Ramo A, a luz: carbureto de 1924 virou cal; o de 1899 é novo · regulamento da guarita (1899) →
##   lamparina montada na bica (carbureto embaixo, água em cima, gotejador, pederneira) →
##   a galeria fica clara e pode ser fotografada.
## Ramo B, o pai: retalho "Conte as chapas" + escala da noite (livro de ponto, 1899) + quadro de
##   1924 → gancho 14 (não estava na escala) → cartão 14 do relógio de ponto: entrada às 3h01 ·
##   casaco de 1899 com o bilhete do pai.
## Ramo C, a perícia: livro do paiol (1899) → a linha de 14/08, 2h45, não fecha · rótulo do
##   pavio (2 min por metro) × 8,5 m → acenderam às 3h00 → relógio do escritório → chave da mesa
##   → apólice + recibo → cláusula IV.
## Galeria: mapa de 1899 + chama da lamparina → Galeria II (pé de cabra) → travessa: 31 chapas.
## Fim: a lembrança no pavio de 1899 (depois do pavio, das chapas e do casaco) + auditoria + cláusula.
## Desenho completo no documento do Capítulo 5 (docs/cap5-mina-da-aurora.md).

const Names := preload("res://scripts/game/names.gd")
const I18n := preload("res://scripts/game/i18n.gd")

## Quadro de chapas: 40 ganchos, 8 por fileira. Escala da noite de 13 para 14/08/1899 (30 chapas).
const HOOKS := 40
const ESCALA := [1, 2, 3, 4, 5, 6, 8, 9, 11, 12, 13, 15, 16, 17, 19, 20, 21, 22, 23, 25, 26, 27, 28, 30, 31, 33, 34, 36, 37, 39]
## Ganchos com chapa em 1924 (homens de outras turmas, que saíram); em 1899 também o 14.
const HANGING_1924 := [7, 10, 18, 24, 29, 32, 35, 38, 40]
const FATHER_TAG := 14
## Centro de cada gancho em quadro_chapas_zoom_1924/1899 (1920x1080): colunas e fileiras.
const HOOK_X := [180, 400, 622, 843, 1063, 1285, 1507, 1730]
const HOOK_Y := [147, 342, 530, 720, 908]

## Livro do paiol, agosto de 1899. A última linha tira 12 cartuchos e o saldo não baixa.
## Cada lançamento ocupa uma faixa nas duas páginas: data, movimento e saldo à esquerda;
## destino e assinatura à direita.
const PAIOL_LEFT := ["10/08 · Entrada 60 · Saldo 60", "11/08 · Saída 8 · Saldo 52", "12/08 · Saída 10 · Saldo 42",
	"13/08 · Saída 6 · Saldo 36", "14/08, 2h45 · Saída 12 e 8,5 m de pavio lento · Saldo 36"]
const PAIOL_RIGHT := ["Compra · Apontador", "Galeria II · Apontador", "Galeria nova · Apontador", "Galeria III · Apontador",
	"Galeria nova · J. M."]
const PAIOL_OPTIONS := ["10/08", "11/08", "12/08", "13/08", "14/08, 2h45"]
const PAIOL_WRONG := "14/08, 2h45"
## Linhas da tabela do paiol em paiol_zoom_1899: página esquerda (data, movimento, saldo) e
## direita (destino, assinatura), uma faixa por lançamento.
const PAIOL_ROWS := [[215, 125], [345, 145], [495, 135], [635, 135], [778, 137]]


static func paiol_rects() -> Array:
	var rects: Array = []
	for x in [[395, 545], [1045, 595]]:
		for row in PAIOL_ROWS:
			rects.append(Rect2(x[0], row[0], x[1], row[1]))
	return rects

## O último fogo: 8,5 m de pavio a 2 minutos por metro = 17 minutos antes da explosão (3h17).
const LAST_FIRE := [3, 0]

const CLAUSES := ["I · Desabamento", "II · Inundação", "III · Incêndio", "IV · Sinistro provocado", "V · Aviso em 30 dias"]
const RIGHT_CLAUSE := "IV · Sinistro provocado"

## Montagem da lamparina (regulamento da guarita, 1899).
const LAMP := ["carb_baixo", "agua_cima", "gotejador", "pederneira"]
const LAMP_BUTTONS := [["Carbureto embaixo", "carb_baixo", "click"], ["Carbureto em cima", "carb_cima", "click"],
	["Água embaixo", "agua_baixo", "click"], ["Água em cima", "agua_cima", "click"],
	["Abrir o gotejador", "gotejador", "tick"], ["Riscar a pederneira", "pederneira", "tick"]]
const REGULAMENTO := ["Regulamento das lamparinas", "Nunca risque a pederneira antes do chiado.",
	"O chiado vem quando a água pinga no carbureto.", "A água fica sempre por cima.",
	"Toda entrada e saída se marca no quadro de chapas e no relógio de ponto."]
const REGULAMENTO_RECTS := [Rect2(190, 170, 890, 660)]

## Mapa verdadeiro (mapa_zoom_1899): etiquetas nos quadrinhos vazios da arte.
const MAP_LABELS := ["Galeria I", "Galeria II", "Travessa, vedada em 10/08/99", "Galeria principal", "Galeria nova", "Galeria III"]
const MAP_RECTS := [Rect2(845, 240, 128, 55), Rect2(1345, 368, 128, 55), Rect2(1238, 568, 130, 55),
	Rect2(555, 668, 130, 55), Rect2(1222, 863, 130, 55), Rect2(935, 690, 165, 42)]

## Escala no livro de ponto (ponto_zoom_1899): as duas páginas pautadas.
const PONTO_RECTS := [Rect2(580, 320, 520, 420), Rect2(1240, 360, 560, 420)]
## Mostrador em relogio_escritorio_zoom (centro 958, 412; raio 192): recorte quadrado para o painel.
const OFFICE_DIAL := Rect2(756, 210, 404, 404)

## Bocas da encruzilhada, da esquerda para a direita (a murada é a galeria nova).
const RIGHT_MOUTH := "boca_2"


static func on_start(gs) -> void:
	gs.add_note("Amanhece. A carta do coronel fala da galeria nova. O lacre dela foi colado com linha amarela: Celeste leu antes de mim.")
	gs.say("Saí da capela antes de o sino parar. O caminho do morro termina na boca da Mina da Aurora. Amanhece.")


static func interact(gs, id: String) -> Dictionary:
	var past: bool = gs.is_past()
	match id:
		"passaro":
			gs.play("bird")
			gs.say("Um bem-te-vi no arco da mina. Canta uma vez e fica olhando para mim.")
		"cavalo":
			gs.say("Um cavalo selado, amarrado ao poste. Na sela, as iniciais J. M. O dono não deve estar longe.")
		"vagonete":
			return _vagonete(gs, past)
		"boca":
			return _boca(gs, past)
		"bica":
			return _bica(gs, past)
		"quadro":
			return _quadro(gs, past)
		"relogio_ponto":
			return _relogio_ponto(gs)
		"regulamento":
			return _regulamento(gs)
		"lamparinas":
			return _lamparinas(gs, past)
		"lata":
			return _lata(gs, past)
		"rolo_pavio":
			return _rolo(gs, past)
		"mapa_parede":
			gs.say("O mapa oficial da mina, pregado na parede: Galerias I, II e III. Nenhuma galeria nova.")
		"relogio_escritorio":
			return _relogio(gs, past)
		"janela":
			gs.say("Lá fora, as casas da vila acesas e a torre do poço velho contra a lua." if past
				else "Lá fora, o sol nasce atrás da torre do poço velho. A gaiola de descer está lá em cima, parada.")
		"chapeu":
			gs.say("Um chapéu de feltro na cadeira, ainda quente. O coronel acabou de sair.")
		"livro_ponto":
			return _livro_ponto(gs)
		"mapa_mesa":
			return _mapa(gs)
		"livro_paiol":
			return _paiol(gs)
		"gaveta_mesa":
			return _gaveta(gs, past)
		"boca_1", "boca_2", "boca_3", "boca_4":
			return _boca_galeria(gs, id, past)
		"casaco":
			return _casaco(gs)
		"pavio":
			return _pavio(gs)
		"vagonete_galeria":
			gs.say("Um vagonete vazio, encostado nos trilhos. Atrás dele caberia uma criança.")
	return {}


# --- Entrada ----------------------------------------------------------------

static func _vagonete(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O vagonete em pé nos trilhos, carregado de pedra. Ainda está quente do dia.")
		return {}
	if gs.has_flag("pe_de_cabra_pego"):
		gs.say("O vagonete tombado, vazio. Uma roda ainda gira com o vento.")
		return {}
	gs.set_flag("pe_de_cabra_pego")
	gs.play("pickup")
	gs.say("Debaixo do vagonete tombado, entre ferramentas comidas de ferrugem, um pé de cabra inteiro.")
	gs.add_item("pe_de_cabra")
	gs.commit()
	return {}


static func _boca(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A grade aberta, dois lampiões acesos. Lá de dentro vêm marteladas e vozes. Ninguém guarda a porta.")
		return {}
	if not gs.has_flag("tabuas_soltas"):
		if gs.selected_item != "pe_de_cabra":
			gs.play("lock_fail")
			gs.say("Tábuas pregadas em X sobre a boca da mina. Atrás delas, uma grade de ferro.")
			return {}
		gs.set_flag("tabuas_soltas")
		gs.selected_item = ""
		gs.add_note("Atrás das tábuas, uma grade com corrente e cadeado. Na corrente, o lacre sanitário de Augusto, de 15/08/1899, rompido e amarrado de novo com linha amarela.")
		gs.play("drawer")
		gs.say("Os pregos gemem e cedem. Atrás das tábuas, a grade, a corrente e um lacre de chumbo: \"Interditada por ordem sanitária. Dr. A. Monteverde, 15/08/1899.\" Rompido, e amarrado de novo com linha amarela.")
		gs.commit()
		return {}
	if not gs.has_flag("linha_puxada"):
		gs.set_flag("linha_puxada")
		gs.add_note("Puxei a linha amarela que entrava pela grade. Na ponta, a chave do cadeado e um retalho bordado: \"Conte as chapas.\"")
		gs.play("page")
		gs.say("A linha amarela entra pela grade, no escuro. Puxo devagar. Na ponta vêm a chave do cadeado e um retalho bordado.")
		gs.add_item("chave_grade")
		gs.add_item("retalho")
		gs.commit()
		return {}
	if not gs.has_flag("grade_aberta"):
		if gs.selected_item != "chave_grade":
			gs.play("lock_fail")
			gs.say("A grade, fechada com corrente e cadeado. Celeste deixou a chave para mim.")
			return {}
		gs.set_flag("grade_aberta")
		gs.selected_item = ""
		gs.remove_item("chave_grade")
		gs.add_note("Abri a grade da mina. Lá dentro, escuro total: sem luz, não dou dez passos.")
		gs.play("lock_open")
		gs.say("O cadeado abre. A grade range e se abre para um escuro que respira frio.")
		gs.commit()
		return {}
	if not gs.has_flag("lamparina_acesa"):
		gs.say("A grade aberta. Lá dentro, escuro total. Sem luz, não dou dez passos.")
	else:
		gs.say("A grade aberta. A lamparina chia na minha mão.")
	return {}


# --- Ramo A: a luz ----------------------------------------------------------

static func _regulamento(gs) -> Dictionary:
	if not gs.has_flag("leu_regulamento"):
		gs.set_flag("leu_regulamento")
		gs.add_note("Regulamento das lamparinas (guarita, 1899): nunca riscar a pederneira antes do chiado; o chiado vem quando a água pinga no carbureto; a água fica sempre por cima.")
		gs.commit()
	return {"open": "zoom", "art": "regulamento_zoom_1899", "overlay": "paper",
		"data": {"lines": REGULAMENTO, "rects": REGULAMENTO_RECTS, "wrap": true, "max_size": 54},
		"caption": "Pregado na guarita, ao lado do quadro de chapas, o regulamento novo, com o desenho de uma lamparina."}


static func _lamparinas(gs, past: bool) -> Dictionary:
	if past:
		gs.say("Lamparinas de carbureto, limpas e cheias, uma para cada turma.")
		return {}
	if gs.has_flag("lamparina_pega"):
		gs.say("Três lamparinas e um gancho vazio. A minha é a quarta.")
		return {}
	gs.set_flag("lamparina_pega")
	gs.play("pickup")
	gs.say("Uma lamparina de carbureto de mineiro. Seca: o depósito de baixo está vazio.")
	gs.add_item("lamparina")
	gs.commit()
	return {}


static func _lata(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("A lata de carbureto. Dentro, só pó branco, sem cheiro: em vinte e cinco anos de umidade, o carbureto virou cal.")
		return {}
	if gs.has_flag("carbureto_pego"):
		gs.say("A lata está vazia. Peguei o que precisava.")
		return {}
	gs.set_flag("carbureto_pego")
	gs.add_note("Em 1924 o carbureto virou cal. Peguei carbureto novo em 1899: pedras cinzentas que cheiram a alho quando molham.")
	gs.play("pickup")
	gs.say("Em 1899 a lata é nova: pedras cinzentas, ásperas. Pego um punhado.")
	gs.add_item("carbureto")
	gs.commit()
	return {}


static func _bica(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A bica corre fria. Uma caneca de lata pendurada num prego.")
		return {}
	if gs.has_flag("lamparina_acesa"):
		gs.say("A água da bica, fria como em 1899.")
		return {}
	if gs.selected_item != "lamparina":
		gs.say("Água da serra, fria, correndo há vinte e cinco anos para ninguém.")
		return {}
	if not gs.has_item("carbureto"):
		gs.play("lock_fail")
		gs.say("Tenho água, mas a lamparina precisa de carbureto. O de hoje virou cal.")
		return {}
	return {"open": "sequence", "id": "lamparina", "title": "Montar a lamparina",
		"caption": "Dois depósitos, um gotejador, uma pederneira. Em que ordem?",
		"buttons": LAMP_BUTTONS, "submit": "Acender", "max": 4}


static func try_lamp(gs, sequence: Array) -> bool:
	if sequence == LAMP:
		gs.set_flag("lamparina_acesa")
		gs.selected_item = ""
		gs.remove_item("lamparina")
		gs.remove_item("carbureto")
		gs.add_item("lamparina_acesa")
		gs.add_note("Montei a lamparina na bica: carbureto embaixo, água em cima, o gotejador aberto, e só depois do chiado a pederneira. Agora posso descer e fotografar lá dentro.")
		gs.play("lock_open")
		gs.say("A água pinga, o carbureto chia, a pederneira solta a faísca. Uma chama clara, com cheiro de alho.")
		gs.commit()
		return true
	gs.play("lock_fail")
	if sequence.has("carb_cima") or sequence.has("agua_baixo"):
		gs.say("A água afogou o carbureto. Esvazio, seco e recomeço.")
	elif sequence.has("pederneira") and sequence.find("pederneira") < sequence.find("gotejador"):
		gs.say("Risco a pederneira: nada. Sem o chiado do gás, não há chama.")
	elif not sequence.has("pederneira"):
		gs.say("O gás chia, mas ninguém riscou a pederneira.")
	else:
		gs.say("Alguma coisa ficou fora de ordem. A chama não pega.")
	return false


# --- Ramo B: o pai ----------------------------------------------------------

static func _livro_ponto(gs) -> Dictionary:
	if not gs.has_flag("leu_escala"):
		gs.set_flag("leu_escala")
		gs.add_note(I18n.f("Escala da noite de 13 para 14/08/1899, turma da galeria nova (livro de ponto): chapas %s. São 30.", ", ".join(ESCALA.map(func(n): return str(n)))))
		gs.commit()
	var lines: Array = ["Turma da galeria nova", "Noite de 13 para 14 de agosto de 1899", "Chapas:"]
	var row: Array = []
	for n in ESCALA:
		row.append(str(n))
		if row.size() == 6:
			lines.append(" · ".join(row))
			row = []
	if not row.is_empty():
		lines.append(" · ".join(row))
	return {"open": "zoom", "art": "ponto_zoom_1899", "overlay": "paper",
		"data": {"lines": lines, "rects": PONTO_RECTS, "wrap": true, "max_size": 50},
		"caption": "O livro de ponto, aberto na escala desta noite. O apontador anota as chapas, não os nomes."}


static func _quadro(gs, past: bool) -> Dictionary:
	var labels: Array = []
	for i in HOOKS:
		labels.append(str(i + 1))
	if past:
		return {"open": "zoom", "art": "quadro_chapas_zoom_1899", "overlay": "paper",
			"data": {"lines": labels, "rects": _hook_label_rects(), "max_size": 40},
			"caption": "O quadro de chapas, quase três da manhã. Trinta ganchos vazios: a turma da galeria nova está lá dentro. A chapa 14 ainda está pendurada."}
	if gs.has_flag("pai_entrou"):
		gs.say("O gancho 14, vazio. Meu pai pegou a chapa às 3h01 e não voltou para pendurá-la.")
		return {}
	return {"open": "choice", "id": "quadro", "title": "Quadro de chapas", "options": labels,
		"art": "quadro_chapas_zoom_1924", "cells": _hook_cells(), "labels": true,
		"caption": "Quarenta ganchos numerados. Trinta e um vazios: as chapas desceram com os homens e não voltaram."}


## Toque no gancho: número logo à esquerda da plaquinha (célula maior que o gancho, ≥ 48 dp).
static func _hook_cells() -> Array:
	var cells: Array = []
	for y in HOOK_Y:
		for x in HOOK_X:
			cells.append(Rect2(x - 105, y - 80, 210, 190))
	return cells


static func _hook_label_rects() -> Array:
	var rects: Array = []
	for y in HOOK_Y:
		for x in HOOK_X:
			rects.append(Rect2(x - 100, y - 22, 62, 44))
	return rects


static func choose_hook(gs, option: String) -> Dictionary:
	var n := int(option)
	if HANGING_1924.has(n):
		gs.play("tick")
		gs.say(I18n.f("Gancho %d: a chapa ainda está aqui. Esse homem saiu da mina.", n))
		return {}
	if ESCALA.has(n):
		gs.play("tick")
		gs.say(I18n.f("Gancho %d: vazio. Estava na escala da noite.", n) if gs.has_flag("leu_escala")
			else I18n.f("Gancho %d: vazio, como outros trinta. Quem estava na escala daquela noite?", n))
		return {}
	if not gs.has_flag("leu_escala"):
		gs.play("tick")
		gs.say(I18n.f("Gancho %d: vazio, como outros trinta. Quem estava na escala daquela noite?", n))
		return {}
	gs.set_flag("pai_entrou")
	gs.add_note("Morreram 31; a escala tinha 30. A chapa que falta é a 14, e não estava na escala. No relógio de ponto, a 14 deve ter deixado o cartão.")
	gs.play("lock_open")
	gs.say("Gancho 14: vazio, e fora da escala. Morreram trinta e um; escalaram trinta. Alguém entrou sem ser chamado.")
	gs.commit()
	return {"close": true}


static func _relogio_ponto(gs) -> Dictionary:
	if gs.has_flag("cartao_pego"):
		gs.say("O relógio de ponto parou às 3h17, como todos os outros.")
		return {}
	if not gs.has_flag("pai_entrou"):
		gs.say("O relógio de ponto, parado às 3h17. Na fenda, cartões numerados. Sem saber qual procurar, são só papéis.")
		return {}
	gs.set_flag("cartao_pego")
	gs.add_note("Cartão de ponto 14: Tomás Vaz, entrada às 3h01, sem saída. Meu pai, afastado desde 1897, entrou na mina naquela noite.")
	gs.play("page")
	gs.say("Na fenda do relógio, o cartão 14. Tomás Vaz. Entrada: 3h01. Saída: nenhuma.")
	gs.add_item("cartao_14")
	_father_knew(gs)
	gs.commit()
	return {}


## Pavio aceso às 3h00 e cartão às 3h01: ele sabia.
static func _father_knew(gs) -> void:
	if gs.has_flag("cartao_pego") and gs.has_flag("hora_pavio") and not gs.has_flag("pai_sabia"):
		gs.set_flag("pai_sabia")
		gs.add_note("Acenderam o pavio às 3h00. Meu pai entrou às 3h01. Ele sabia, e entrou para tirar os homens.")


static func _casaco(gs) -> Dictionary:
	if not gs.has_flag("pai_entrou"):
		gs.say("Um casaco de homem, puído nos cotovelos, num prego ao lado da grade nova.")
		return {}
	if gs.has_flag("casaco_pai"):
		gs.say("O casaco do meu pai. Ele entrou sem ele, com pressa.")
		return {}
	gs.set_flag("casaco_pai")
	gs.add_note("Na galeria de 1899, o casaco do meu pai num prego. No bolso, um bilhete para mim: \"Lu, se o pai demorar, vai com a madrinha.\"")
	gs.play("page")
	gs.say("No bolso do casaco, um bilhete escrito com carvão, com o meu apelido de menina. O casaco é do meu pai.")
	gs.add_item("bilhete_tomas")
	gs.commit()
	return {}


# --- Ramo C: a perícia ------------------------------------------------------

static func _paiol(gs) -> Dictionary:
	if gs.has_flag("leu_paiol") and not gs.has_flag("auditoria_ok"):
		return {"open": "choice", "id": "paiol", "title": "Livro do paiol: que linha não fecha?", "options": PAIOL_OPTIONS,
			"columns": 5, "caption": "Saldo anterior menos a saída deve dar o saldo da linha. Uma perita confere antes de tudo."}
	if not gs.has_flag("leu_paiol"):
		gs.set_flag("leu_paiol")
		var entries: Array = []
		for i in PAIOL_LEFT.size():
			entries.append(I18n.t(PAIOL_LEFT[i]) + " · " + I18n.t(PAIOL_RIGHT[i]))
		gs.add_note(I18n.t("Livro do paiol, agosto de 1899:") + " " + " / ".join(entries) + ".")
		gs.commit()
	return {"open": "zoom", "art": "paiol_zoom_1899", "overlay": "paper",
		"data": {"lines": PAIOL_LEFT + PAIOL_RIGHT, "rects": paiol_rects(), "wrap": true, "max_size": 40},
		"caption": "O livro do paiol, com a tinta da última linha ainda fresca. Toque de novo para apontar a linha que não fecha."}


static func choose_paiol(gs, option: String) -> Dictionary:
	if option != PAIOL_WRONG:
		gs.play("tick")
		gs.say(I18n.f("%s: a conta fecha.", I18n.t(option)))
		return {}
	gs.set_flag("auditoria_ok")
	gs.add_note("Auditoria do paiol: às 2h45 de 14/08 saíram 12 cartuchos e 8,5 m de pavio lento para a galeria nova, e o saldo não baixou. Assinado J. M.: o coronel tirou a dinamite com a própria mão.")
	gs.play("lock_open")
	gs.say("14 de agosto, 2h45: doze cartuchos e oito metros e meio de pavio, e o saldo continua 36. Assinado J. M. O coronel tirou a dinamite com a própria mão.")
	gs.commit()
	return {"close": true}


static func _rolo(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O rolo de pavio, novo. Falta um bom pedaço; a ponta foi cortada há pouco.")
		return {}
	if not gs.has_flag("leu_rotulo"):
		gs.set_flag("leu_rotulo")
		gs.add_note("Rótulo do rolo de pavio: \"Pavio lento de segurança. Queima um metro a cada dois minutos.\"")
		gs.commit()
	gs.say("No rótulo do rolo: \"Pavio lento de segurança. Queima um metro a cada dois minutos.\"")
	return {}


static func _relogio(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O relógio do escritório anda. Faltam cinco minutos para as três.")
		return {}
	if gs.has_flag("hora_pavio"):
		gs.say("O relógio marca 3h00, a hora em que acenderam o pavio. A portinhola do pêndulo está aberta.")
		return {}
	if not gs.has_flag("viu_plaquinha_relogio"):
		gs.set_flag("viu_plaquinha_relogio")
		gs.add_note("No relógio do escritório, parado às 3h17, uma plaquinha: \"Acertar pela hora do último fogo.\"")
		gs.commit()
	return {"open": "clock_set", "id": "escritorio", "art": "relogio_escritorio_zoom", "region": OFFICE_DIAL, "title": "Relógio do escritório",
		"caption": "Na plaquinha de latão: \"Acertar pela hora do último fogo.\"", "submit": "Soltar o pêndulo"}


static func set_clock(gs, hour: int, minute: int) -> bool:
	if hour % 12 != LAST_FIRE[0] or minute != LAST_FIRE[1]:
		gs.play("tick")
		gs.say("O pêndulo balança, para, e nada acontece. Não é a hora do último fogo.")
		return false
	gs.set_flag("hora_pavio")
	gs.add_note("Oito metros e meio de pavio, a dois minutos por metro: dezessete minutos. A explosão foi às 3h17; o pavio foi aceso às 3h00. No relógio do escritório, a chave da mesa.")
	gs.play("chime")
	gs.say("Três badaladas. A portinhola do pêndulo se abre: presa com cera, uma chavinha de gaveta.")
	gs.add_item("chave_mesa")
	_father_knew(gs)
	gs.commit()
	return true


static func _gaveta(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A gaveta da mesa, trancada. A chave está no bolso de alguém.")
		return {}
	if gs.has_flag("clausula_ok"):
		gs.say("A gaveta da mesa, vazia. A apólice e o recibo estão comigo.")
		return {}
	if not gs.has_flag("gaveta_mesa_aberta"):
		if gs.selected_item != "chave_mesa":
			gs.play("lock_fail")
			gs.say("A gaveta da mesa do administrador, trancada.")
			return {}
		gs.set_flag("gaveta_mesa_aberta")
		gs.selected_item = ""
		gs.remove_item("chave_mesa")
		gs.add_note("Na gaveta da mesa: a apólice da Companhia Guanabara de Seguros e o recibo da indenização de 1899, \"desabamento natural\". É a companhia em que eu trabalho.")
		gs.play("drawer")
		gs.say("Na gaveta, dois papéis com um guarda-chuva gravado: a apólice da mina e o recibo da indenização. A Companhia Guanabara. A minha companhia.")
		gs.add_item("apolice")
		gs.add_item("recibo")
		gs.commit()
		return {}
	return {"open": "choice", "id": "clausula", "title": "Perícia: que cláusula o recibo violou?", "options": CLAUSES, "columns": 3,
		"caption": "O recibo pagou um \"desabamento natural\". A carta do coronel diz outra coisa."}


static func choose_clause(gs, option: String) -> Dictionary:
	if option != RIGHT_CLAUSE:
		gs.play("tick")
		gs.say(I18n.f("%s: essa cláusula não muda nada. O que a carta do coronel confessa?", I18n.t(option)))
		return {}
	gs.set_flag("clausula_ok")
	gs.add_note("Perícia: a cláusula IV excluía sinistro provocado pelo segurado ou a seu mando. O coronel mandou explodir a galeria. A indenização de 1899 foi uma fraude.")
	gs.play("lock_open")
	gs.say("Cláusula IV: sinistro provocado pelo segurado, ou a seu mando. \"Mandei fechar a galeria e acender o pavio.\" A companhia pagou uma fraude, e eu tenho a prova.")
	gs.commit()
	return {"close": true}


# --- A galeria --------------------------------------------------------------

static func _mapa(gs) -> Dictionary:
	if not gs.has_flag("leu_mapa"):
		gs.set_flag("leu_mapa")
		gs.add_note("Mapa verdadeiro, 1899: da encruzilhada saem as Galerias I, II, III e a galeria nova, que vai até debaixo da capela. Uma travessa liga a Galeria II à nova, vedada em 10/08/1899.")
		gs.commit()
	return {"open": "zoom", "art": "mapa_zoom_1899", "overlay": "paper",
		"data": {"lines": MAP_LABELS, "rects": MAP_RECTS, "max_size": 30},
		"caption": "O mapa verdadeiro, a lápis. A galeria nova corre até debaixo da capela. Uma travessa tracejada a liga à Galeria II, cortada por duas barras."}


static func _boca_galeria(gs, id: String, past: bool) -> Dictionary:
	if past:
		match id:
			"boca_4":
				gs.say("A galeria nova, de grade aberta. Lá no fundo, lamparinas acesas e vozes de homens trabalhando.")
			_:
				gs.say("Uma galeria vazia a esta hora. A turma da noite está toda na nova.")
		return {}
	if not gs.has_flag("lamparina_acesa"):
		gs.say("Escuro demais. Sem luz, não dou dez passos.")
		return {}
	if id == "boca_4":
		gs.say("Alvenaria, com \"1899\" riscado na argamassa. Atrás dela, a galeria nova. Por aqui, não.")
		return {}
	if id != RIGHT_MOUTH:
		gs.say("A chama da lamparina fica de pé. Ar parado: atrás das tábuas, só pedra." if gs.selected_item != "pe_de_cabra"
			else "A chama fica de pé aqui. Não vou arrancar tábuas às cegas.")
		return {}
	if gs.has_flag("boca_certa"):
		return _travessa(gs)
	if gs.selected_item != "pe_de_cabra":
		gs.say("A chama da lamparina se deita para dentro, por entre as tábuas. Há ar do outro lado.")
		return {}
	gs.set_flag("boca_certa")
	gs.selected_item = ""
	gs.add_note("A chama se deitou na boca da Galeria II. Arranquei as tábuas: é por ela que se chega à travessa da galeria nova.")
	gs.play("drawer")
	gs.say("As tábuas da Galeria II cedem. A chama se deita, e o ar frio vem com cheiro de terra molhada, o mesmo do nicho da capela.")
	gs.commit()
	return _travessa(gs)


static func _travessa(gs) -> Dictionary:
	var result := {"open": "zoom", "art": "galeria_nova_zoom",
		"caption": "No fim da travessa, a alvenaria que o coronel mandou erguer. Um buraco pequeno, quebrado por dentro, a picareta. Não passava um homem. Passavam as chapas, uma a uma, para alguém saber quem estava lá."}
	if not gs.has_flag("chapas_achadas"):
		result["action"] = {"label": "Pegar a chapa 14", "id": "c5_chapa"}
	return result


static func _pavio(gs) -> Dictionary:
	if not (gs.has_flag("hora_pavio") and gs.has_flag("chapas_achadas") and gs.has_flag("casaco_pai")):
		gs.say("Um pavio estendido no chão, da galeria nova até aqui. Não se vê chama, mas há cheiro de pólvora: já está aceso.")
		return {}
	return {"open": "zoom", "art": "galeria_1899", "region": Rect2(900, 380, 1020, 560),
		"caption": "O pavio corre pelo chão até a grade da galeria nova. Já riscaram o fósforo: o pavio lento queima por dentro, sem chama, um metro a cada dois minutos.",
		"action": {"label": "Puxar o pavio", "id": "c5_pavio"}}


static func zoom_action(gs, action_id: String) -> void:
	match action_id:
		"c5_chapa":
			if gs.has_flag("chapas_achadas"):
				return
			gs.set_flag("chapas_achadas")
			gs.add_note("Na travessa vedada, 31 chapas de latão no chão. Os homens as passaram pelo buraco, uma a uma. Peguei a 14.")
			gs.play("pickup")
			gs.say("Conto trinta e uma chapas. A 14 está mais perto do buraco, como se tivesse sido a última. Fica comigo.")
			gs.add_item("chapa_14")
			gs.commit()
		"c5_pavio":
			if gs.has_flag("lembranca"):
				return
			gs.set_flag("lembranca")
			gs.add_note("Puxei o pavio em 1899 e ele não se soltou. O passado resiste. E eu me lembrei: eu estava atrás do vagonete. Eu vi.")
			gs.play("enter_past")
			gs.say("Puxo o pavio com as duas mãos. Ele não se solta. O passado resiste. E então eu me lembro.")
			gs.commit()


static func stage(gs) -> String:
	for pair in [
		["pe_de_cabra_pego", "c5_pe_de_cabra"], ["tabuas_soltas", "c5_tabuas"], ["grade_aberta", "c5_grade"],
		["carbureto_pego", "c5_carbureto"], ["lamparina_acesa", "c5_lamparina"], ["pai_entrou", "c5_chapa"],
		["auditoria_ok", "c5_auditoria"], ["hora_pavio", "c5_pavio"], ["clausula_ok", "c5_clausula"],
		["boca_certa", "c5_boca"], ["chapas_achadas", "c5_chapas"], ["casaco_pai", "c5_casaco"], ["lembranca", "c5_lembranca"],
	]:
		if not gs.has_flag(pair[0]):
			return pair[1]
	return "fim"


static func complete(gs) -> bool:
	return gs.has_flag("lembranca") and gs.has_flag("auditoria_ok") and gs.has_flag("clausula_ok")


## Estado de quem terminou o Capítulo 5 (usado ao começar o Epílogo pelo menu).
static func apply_completed(gs) -> void:
	for flag in ["pe_de_cabra_pego", "tabuas_soltas", "linha_puxada", "grade_aberta", "leu_regulamento", "lamparina_pega",
			"carbureto_pego", "lamparina_acesa", "leu_escala", "pai_entrou", "cartao_pego", "leu_paiol", "auditoria_ok",
			"leu_rotulo", "viu_plaquinha_relogio", "hora_pavio", "pai_sabia", "gaveta_mesa_aberta", "clausula_ok", "leu_mapa",
			"boca_certa", "chapas_achadas", "casaco_pai", "lembranca"]:
		gs.set_flag(flag)
	for item in ["pe_de_cabra", "retalho", "chave_grade", "carbureto", "lamparina", "lamparina_acesa", "cartao_14",
			"chave_mesa", "apolice", "recibo", "bilhete_tomas", "carta_coronel"]:
		gs.remove_item(item)
	if not gs.has_item("chapa_14"):
		gs.add_item("chapa_14")
	gs.add_note("Eu vi o pavio aceso às 3h00. Meu pai entrou às 3h01 para tirar os homens. A companhia em que trabalho pagou a fraude.")
