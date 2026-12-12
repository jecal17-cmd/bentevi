extends RefCounted
## Regras do Epílogo — A Gaiola. 11 etapas, 3 vistas (cocheira, quarto do coronel, poço velho).
## Cocheira: a caixa de lata do cocheiro abre com a hora que ele não esquece (3-0-0) → vale
##   de uma pepita · em 1899, o chapéu do prego é de "D. Ramos, apontador" → com o vale na
##   carruagem, Damião Ramos confessa: riscou o fósforo às 3h00 e pôs a pepita na boca do
##   coronel → manivela do sarilho.
## Quarto: o vidro de dedaleira ("10 gotas às 2h40") · o relógio parado na hora oficial (2h40);
##   acertado na hora verdadeira (3h17), solta o bilhete de Ester e a chave do portão ·
##   em 1899, o livro do ouro desviado.
## Poço: portão aberto → placa de sinais do sarilho (1899) → descer a gaiola (1924).
## Relatório de perícia na escrivaninha do quarto: quem provocou, quem acendeu, quem atestou.
## Fim: abrir a gaiola do poço depois do relatório. Desenho em docs/epilogo-a-gaiola.md.

const I18n := preload("res://scripts/game/i18n.gd")

## A hora que o cocheiro não esquece: o pavio foi aceso às 3h00 (Capítulo 5).
const CAIXA_CODE := "300"

## Chapéus de 1899 na cocheira, da esquerda para a direita, pela plaquinha de cada um.
const HATS := ["Tonho", "Dr. Augusto", "D. Ramos", "Bastião"]
const RIGHT_HAT := "D. Ramos"
## Plaquinhas em chapeus_zoom_1899 (1920x1080): célula de toque e rótulo.
const HAT_CELLS := [Rect2(177, 815, 260, 105), Rect2(617, 815, 262, 105), Rect2(1047, 815, 260, 105), Rect2(1484, 815, 262, 105)]

## Relógio do quarto: parado na hora do atestado; a verdadeira é a dos outros relógios.
const OFFICIAL_TIME := [2, 40]
const TRUE_TIME := [3, 17]
## Mostrador em relogio_quarto_zoom (centro 960, 397; raio 229): recorte quadrado para o painel.
const BEDROOM_DIAL := Rect2(720, 157, 480, 480)

## Livro do ouro (livro_ouro_zoom_1899): as duas páginas pautadas.
const LIVRO_LINES := ["Ouro da galeria nova, por fora dos livros da Companhia",
	"Junho de 1899 · 3 libras", "Julho de 1899 · 5 libras", "Agosto de 1899 · 2 libras",
	"14/08 · Uma pepita ao apontador D. R., pelo serviço da madrugada.",
	"Seguro da mina: 300 contos. A galeria nova, fechada para sempre."]
const LIVRO_RECTS := [Rect2(470, 230, 430, 620), Rect2(1020, 230, 430, 620)]

## Placa do sarilho (placa_sarilho_zoom_1899).
const PLACA := ["Sinais do sarilho", "1 batida no sino: atenção, a gaiola vai mexer.",
	"Solte a trava antes de girar.", "3 batidas: a gaiola desce.", "Gire a manivela e desça no freio."]
const PLACA_RECTS := [Rect2(640, 250, 1000, 590)]
const DESCIDA := ["sino_1", "trava", "sino_3", "manivela", "freio"]
const DESCIDA_BUTTONS := [["Bater 1 vez no sino", "sino_1", "sino_sinal"], ["Bater 3 vezes no sino", "sino_3", "sino_sinal"],
	["Soltar a trava", "trava", "click"], ["Girar a manivela", "manivela", "tick"], ["Frear", "freio", "tick"]]

## Relatório de perícia: três perguntas, sempre as mesmas cinco pessoas.
const PEOPLE := ["Joaquim Monteverde", "Augusto Monteverde", "Ester Monteverde", "Celeste Monteverde", "Damião Ramos"]
const REPORT := [
	["relatorio_1", "Relatório: quem provocou o sinistro?", "Joaquim Monteverde",
		"Quem mandou fechar a galeria e acender o pavio com os homens lá dentro?"],
	["relatorio_2", "Relatório: quem acendeu o pavio, a mando dele?", "Damião Ramos",
		"Às 3h00, um homem de chapéu riscou o fósforo. Quem recebeu a pepita pelo serviço?"],
	["relatorio_3", "Relatório: quem atestou em falso?", "Augusto Monteverde",
		"O laudo de 1899 diz \"desabamento natural\". Os atestados da botica dizem \"febre\". Quem assinou?"],
]


static func on_start(gs) -> void:
	gs.add_item("relatorio")
	gs.add_note("Saí da mina com o dia claro. A carruagem me esperava na estrada e me trouxe de volta ao casarão, pela cocheira.")
	gs.add_note("O relatório da perícia está em branco. Para a Companhia pagar ou cobrar, preciso de três nomes: quem provocou, quem acendeu, quem atestou.")
	gs.say("A carruagem para na cocheira do casarão. O cocheiro desce sem uma palavra e some atrás dos cavalos.")


static func interact(gs, id: String) -> Dictionary:
	var past: bool = gs.is_past()
	match id:
		"carruagem":
			return _carruagem(gs, past)
		"arreios":
			gs.say("Arreios, rédeas e um chicote, engraxados para uma noite de festa." if past
				else "Arreios e rédeas gastos, ainda bem cuidados. Alguém continua engraxando o couro.")
		"chapeu_prego":
			if not gs.has_flag("viu_chapeu_prego"):
				gs.set_flag("viu_chapeu_prego")
				gs.commit()
			gs.say("Um chapéu de feltro surrado, pendurado num prego: copa amassada no meio, aba virada para baixo na frente e uma pena cinzenta na fita.")
		"chapeus":
			return _chapeus(gs)
		"banco":
			gs.say("Um banco comprido, liso de tanto uso." if past
				else "Um banco comprido. Em cima dele, uma caixa de lata amassada, de cadeado.")
		"caixa":
			return _caixa(gs, past)
		"cavalo_cocheira":
			gs.say("O cavalo come o feno sem pressa. Lá fora, a torre do poço está acesa." if past
				else "O cavalo da carruagem, ainda suado da estrada. Ele me olha e volta ao feno.")
		"portao":
			return _portao(gs, past)
		"cama":
			gs.say("A cama do coronel, feita para uma noite que ainda não acabou. A vela da mesinha está acesa." if past
				else "A cama do coronel, arrumada. Uma fita preta no espaldar. Ninguém dormiu aqui depois dele.")
		"frasco":
			return _frasco(gs)
		"gaiola_quarto":
			gs.play("bird")
			gs.say("A gaiola do bem-te-vi, de portinhola aberta. Na madeira, uma linha amarela amarrada num nó." if not gs.has_flag("hora_morte")
				else "A gaiola de onde o bem-te-vi cantou às 3h17. Celeste abriu a portinhola na manhã seguinte.")
		"janela_quarto":
			gs.say("Lá fora, o quintal escuro e a torre do poço, com a gaiola de descer lá em cima." if past
				else "Pela janela, o quintal e a torre do poço velho. A gaiola de descer está presa lá no alto.")
		"relogio_quarto":
			return _relogio(gs, past)
		"escrivaninha_quarto":
			return _escrivaninha(gs)
		"livro_ouro":
			return _livro(gs)
		"sarilho":
			return _sarilho(gs, past)
		"placa_sarilho":
			return _placa(gs)
		"poco":
			gs.say("A boca do poço, escura. Lá embaixo, água correndo, e ar frio com cheiro de terra molhada." if not past
				else "A boca do poço, acesa por um lampião. Daqui se desce à galeria nova, por dentro da terra.")
		"gaiola_poco":
			return _gaiola_poco(gs, past)
	return {}


# --- Cocheira ---------------------------------------------------------------

static func _caixa(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O banco está vazio. A caixa de lata ainda não está aqui.")
		return {}
	if gs.has_flag("caixa_aberta"):
		gs.say("A caixa de lata do cocheiro, aberta e vazia. O vale está comigo.")
		return {}
	return {"open": "lock", "id": "caixa", "digits": 3, "title": "Caixa de lata. Na tampa, riscado: \"A hora que não esqueço.\""}


static func try_code(gs, code: String) -> bool:
	if code != CAIXA_CODE:
		gs.play("lock_fail")
		gs.say("O cadeado não cede. Que hora um homem não esqueceria?")
		return false
	gs.set_flag("caixa_aberta")
	gs.add_note("A caixa de lata do cocheiro abriu com 3-0-0, a hora em que o pavio foi aceso. Dentro, um vale de uma pepita de ouro, assinado J. M.")
	gs.play("lock_open")
	gs.say("3h00. O cadeado cede. Dentro, embrulhado num lenço, um vale de papel com o selo do coronel.")
	gs.add_item("vale")
	gs.commit()
	return true


static func _chapeus(gs) -> Dictionary:
	if gs.has_flag("chapeu_certo"):
		gs.say("O chapéu de feltro com a pena, sobre a plaquinha \"D. Ramos, apontador\".")
		return {}
	return {"open": "choice", "id": "chapeus", "title": "De quem é o chapéu do prego?", "options": HATS,
		"art": "chapeus_zoom_1899", "cells": HAT_CELLS, "labels": true,
		"caption": "Quatro chapéus, cada um sobre a sua plaquinha. Em 1924, só um deles ficou no prego da cocheira."}


static func choose_hat(gs, option: String) -> Dictionary:
	match option:
		"Tonho":
			gs.say("Tonho, tratador: um chapéu de palha. O do prego é de feltro.")
			return {}
		"Dr. Augusto":
			gs.say("Um chapéu-coco, preto e duro. Augusto nunca usou outro.")
			return {}
		"Bastião":
			gs.say("Bastião, cocheiro: feltro e aba virada, mas sem pena. O do prego tem uma pena cinzenta na fita.")
			return {}
	if not gs.has_flag("viu_chapeu_prego"):
		gs.say("D. Ramos, apontador: feltro amassado, aba virada e uma pena cinzenta na fita. E o chapéu do prego da cocheira, em 1924, como é mesmo?")
		return {}
	gs.set_flag("chapeu_certo")
	gs.add_note("Em 1899, o chapéu de feltro com a pena era de D. Ramos, apontador da mina. Em 1924, está no prego da cocheira: o apontador virou o cocheiro do coronel.")
	gs.play("lock_open")
	gs.say("\"D. Ramos, apontador.\" O apontador da mina, o homem do livro de ponto. Vinte e cinco anos depois, ele dirige a carruagem do coronel.")
	gs.commit()
	return {"close": true}


static func _carruagem(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A carruagem nova, de lanterna acesa, pronta para sair. O cocheiro de hoje não é o de 1924.")
		return {}
	if gs.has_flag("cocheiro_falou"):
		gs.say("Damião ficou sentado no estribo, olhando o chão. Já disse tudo o que tinha para dizer.")
		return {}
	if gs.selected_item != "vale":
		gs.say("Alguém respira dentro da carruagem, de cortina fechada. O cocheiro não quer conversa.")
		return {}
	if not gs.has_flag("chapeu_certo"):
		gs.selected_item = ""
		gs.say("Mostro o vale pela janela. A cortina não se mexe. — Não sei ler, senhora. Não sei de vale nenhum.")
		gs.commit()
		return {}
	gs.set_flag("cocheiro_falou")
	gs.selected_item = ""
	gs.remove_item("vale")
	gs.add_note("Damião Ramos, apontador em 1899 e cocheiro do coronel desde então: às 3h00 de 14/08/1899 ele riscou o fósforo do pavio, a mando do coronel. Foi pago com uma pepita.")
	gs.add_note("Damião pôs a pepita e um punhado de terra da mina na boca do coronel, no velório: \"Para ele levar o ouro que custou os homens.\"")
	gs.play("drawer")
	gs.say("Damião Ramos desce da carruagem e tira o chapéu. — Fui eu que risquei o fósforo, às três. Ele me pagou com uma pepita. No velório, devolvi: pus a pepita e a terra da mina na boca dele, para ele levar. Tome. Tirei isto do poço em 1899, para ninguém mais descer.")
	gs.add_item("manivela")
	gs.commit()
	return {}


static func _portao(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O portão do quintal, aberto. Lá fora, a torre do poço tem um lampião aceso.")
		return {}
	if gs.has_flag("portao_aberto"):
		gs.say("O portão do quintal, aberto. A seta leva ao poço velho.")
		return {}
	if gs.selected_item != "chave_portao":
		gs.play("lock_fail")
		gs.say("O portão do quintal, trancado com um cadeado grande. Pelas grades, a torre do poço velho.")
		return {}
	gs.set_flag("portao_aberto")
	gs.selected_item = ""
	gs.remove_item("chave_portao")
	gs.add_note("Abri o portão do quintal com a chave de Ester. O caminho leva ao poço velho da mina.")
	gs.play("lock_open")
	gs.say("O cadeado cede com um estalo de ferrugem. O portão do quintal se abre para o poço velho.")
	gs.commit()
	return {}


# --- Quarto do coronel ------------------------------------------------------

static func _frasco(gs) -> Dictionary:
	if gs.is_past():
		gs.say("Na mesinha, só a vela acesa. O remédio ainda não está aqui.")
		return {}
	if not gs.has_flag("leu_gotas"):
		gs.set_flag("leu_gotas")
		gs.add_note("No quarto do coronel, um vidro de dedaleira com o rótulo na letra de Augusto: \"10 gotas às 2h40. — A.\" A hora do atestado é a hora do remédio.")
		gs.commit()
	return {"open": "zoom", "art": "quarto_1924", "region": Rect2(0, 560, 420, 236),
		"caption": "Um vidro de dedaleira, quase vazio, e uma colher. No rótulo, a letra de Augusto: \"10 gotas às 2h40. — A.\""}


static func _relogio(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O relógio do quarto anda: quase três da manhã. O coronel ainda não se deitou.")
		return {}
	if gs.has_flag("hora_morte"):
		gs.say("O relógio do quarto marca 3h17, como os outros relógios parados da casa.")
		return {}
	if not gs.has_flag("leu_gotas"):
		gs.say("O relógio do quarto parou às 2h40. Os outros relógios parados da casa marcam 3h17.")
		return {}
	return {"open": "clock_set", "id": "quarto", "art": "relogio_quarto_zoom", "region": BEDROOM_DIAL, "title": "Relógio do quarto", "minute_step": 1,
		"caption": "Parado às 2h40, a hora do remédio e do atestado. No verso do atestado, a letra tremida: \"Os relógios não mentem.\""}


static func set_clock(gs, hour: int, minute: int) -> bool:
	if hour == OFFICIAL_TIME[0] and minute == OFFICIAL_TIME[1]:
		gs.play("tick")
		gs.say("2h40 é a hora que Augusto escreveu. O relógio não se mexe.")
		return false
	if hour != TRUE_TIME[0] or minute != TRUE_TIME[1]:
		gs.play("tick")
		gs.say("O pêndulo balança e para. Não é essa a hora.")
		return false
	gs.set_flag("hora_morte")
	gs.add_note("Bilhete de Ester, escondido no relógio do quarto: às 2h40 Augusto deu o remédio. Às 3h17 o bem-te-vi cantou na gaiola, Joaquim acordou gritando os nomes dos homens e o coração parou. Augusto escreveu 2h40.")
	gs.add_note("Ester deixou a chave do portão do quintal com o bilhete: \"Celeste está no poço.\"")
	gs.play("lock_open")
	gs.say("3h17. Atrás do mostrador, uma portinhola se abre. Um bilhete de letra tremida e uma chave: \"Às 3h17 o pássaro cantou e ele gritou os nomes. Augusto escreveu 2h40. A chave é do portão. Celeste está no poço. — E.\"")
	gs.add_item("chave_portao")
	gs.commit()
	return true


static func _livro(gs) -> Dictionary:
	if not gs.has_flag("leu_livro_ouro"):
		gs.set_flag("leu_livro_ouro")
		gs.add_note("Livro do ouro do coronel, 1899: dez libras de ouro da galeria nova, por fora dos livros da Companhia. Em 14/08, uma pepita ao apontador D. R., pelo serviço da madrugada.")
		gs.commit()
	return {"open": "zoom", "art": "livro_ouro_zoom_1899", "overlay": "paper",
		"data": {"lines": LIVRO_LINES, "rects": LIVRO_RECTS, "wrap": true, "max_size": 46},
		"caption": "O livro do ouro, aberto ao lado da balança. A galeria nova dava ouro, e o ouro não ia para a Companhia."}


static func _escrivaninha(gs) -> Dictionary:
	if gs.has_flag("relatorio_ok"):
		gs.say("O relatório está assinado e lacrado. Falta só uma coisa nesta casa.")
		return {}
	if gs.selected_item != "relatorio":
		gs.say("A escrivaninha do coronel, de tampa fechada. Um bom lugar para escrever um relatório.")
		return {}
	if not (gs.has_flag("cocheiro_falou") and gs.has_flag("hora_morte") and gs.has_flag("leu_livro_ouro")):
		gs.selected_item = ""
		gs.say("Ainda não. Tenho a confissão de uma carta, mas um relatório pede provas: quem acendeu, quem ganhou com o ouro, quando ele morreu.")
		gs.commit()
		return {}
	gs.selected_item = ""
	return _report_question(0)


static func _report_question(index: int) -> Dictionary:
	var q: Array = REPORT[index]
	return {"open": "choice", "id": q[0], "title": q[1], "options": PEOPLE, "columns": 3, "caption": q[3]}


static func choose_report(gs, choice_id: String, option: String) -> Dictionary:
	var index := -1
	for i in REPORT.size():
		if REPORT[i][0] == choice_id:
			index = i
	if index < 0:
		return {}
	if option != REPORT[index][2]:
		gs.play("tick")
		gs.say(I18n.f("%s: uma perita não escreve um nome sem prova.", I18n.t(option)))
		return {}
	gs.play("click")
	if index < REPORT.size() - 1:
		return _report_question(index + 1)
	gs.set_flag("relatorio_ok")
	gs.remove_item("relatorio")
	gs.add_item("relatorio_pronto")
	gs.add_note("Relatório assinado: sinistro provocado por Joaquim Monteverde; pavio aceso por Damião Ramos, a mando dele; laudo e atestados falsos de Augusto Monteverde. A cláusula IV anula a indenização de 1899.")
	gs.play("lock_open")
	gs.say("Assino: Lúcia Vaz, perita. A cláusula IV anula a indenização de 1899. Pela primeira vez, os 31 estão num papel oficial com a causa certa.")
	gs.commit()
	return {"close": true}


# --- Poço velho -------------------------------------------------------------

static func _placa(gs) -> Dictionary:
	if not gs.has_flag("leu_sinais"):
		gs.set_flag("leu_sinais")
		gs.add_note("Placa do sarilho, 1899: 1 batida no sino (atenção), soltar a trava, 3 batidas (desce), girar a manivela e descer no freio.")
		gs.commit()
	return {"open": "zoom", "art": "placa_sarilho_zoom_1899", "overlay": "paper",
		"data": {"lines": PLACA, "rects": PLACA_RECTS, "wrap": true, "max_size": 56},
		"caption": "Uma placa de madeira pregada no poste do sarilho, pintada de novo."}


static func _sarilho(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O sarilho, com a manivela no lugar e a corda esticada. Um sino pequeno no poste, para os sinais.")
		return {}
	if gs.has_flag("gaiola_desceu"):
		gs.say("O sarilho travado de novo. A gaiola está aqui embaixo.")
		return {}
	if not gs.has_item("manivela"):
		gs.say("O sarilho do poço, sem a manivela: só um buraco quadrado no eixo. A gaiola ficou presa lá no alto.")
		return {}
	if gs.selected_item != "manivela":
		gs.say("O eixo do sarilho tem um buraco quadrado do tamanho da manivela de Damião.")
		return {}
	return {"open": "sequence", "id": "sarilho", "title": "Descer a gaiola", "buttons": DESCIDA_BUTTONS, "max": 5, "submit": "Descer",
		"caption": "Manivela encaixada. O sino do poste ainda tem badalo."}


static func try_descida(gs, sequence: Array) -> bool:
	if sequence != DESCIDA:
		gs.play("lock_fail")
		gs.say("A corda range e trava. Não foi assim que a placa mandou.")
		return false
	gs.set_flag("gaiola_desceu")
	gs.selected_item = ""
	gs.remove_item("manivela")
	gs.add_note("Desci a gaiola do poço pelos sinais de 1899. Dentro dela, um ninho de bem-te-vi, amarrado com linha amarela.")
	gs.play("lock_open")
	gs.say("Uma batida, a trava, três batidas. A manivela gira e a gaiola desce devagar, no freio, até a boca do poço. Dentro dela, um ninho.")
	gs.commit()
	return true


static func _gaiola_poco(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A gaiola de descer, lá no alto da torre, pronta para a turma da madrugada.")
		return {}
	if not gs.has_flag("gaiola_desceu"):
		gs.say("A gaiola de descer, presa lá no alto da torre. Daqui não alcanço.")
		return {}
	if gs.has_flag("passaro_solto"):
		gs.say("A gaiola, de portinhola aberta. O ninho ficou; o pássaro voltou ao alto da torre.")
		return {}
	if not gs.has_flag("relatorio_ok"):
		gs.play("bird")
		gs.say("Um bem-te-vi choca num ninho, dentro da gaiola de ferro. Antes de abrir a portinhola, quero terminar o meu relatório.")
		return {}
	gs.set_flag("passaro_solto")
	gs.add_note("Abri a gaiola do poço. O bem-te-vi voou para o alto da torre e cantou. Atrás de mim, Celeste disse o meu nome.")
	gs.play("bird")
	gs.say("Abro a portinhola. O bem-te-vi sai, sobe até a roda da torre e canta uma vez. Atrás de mim, uma voz que não fala há vinte e cinco anos: — Lu.")
	gs.commit()
	return {}


static func stage(gs) -> String:
	for pair in [
		["caixa_aberta", "e_caixa"], ["chapeu_certo", "e_chapeu"], ["cocheiro_falou", "e_cocheiro"],
		["leu_gotas", "e_gotas"], ["hora_morte", "e_relogio"], ["portao_aberto", "e_portao"],
		["leu_sinais", "e_sinais"], ["gaiola_desceu", "e_gaiola"], ["leu_livro_ouro", "e_livro"],
		["relatorio_ok", "e_relatorio"], ["passaro_solto", "e_passaro"],
	]:
		if not gs.has_flag(pair[0]):
			return pair[1]
	return "fim"


static func complete(gs) -> bool:
	return gs.has_flag("passaro_solto")
