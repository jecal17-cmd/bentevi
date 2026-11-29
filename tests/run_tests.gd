extends SceneTree
## Testes das regras do jogo:
##   godot --headless -s tests/run_tests.gd

const GameStateScript := preload("res://scripts/game/game_state.gd")
const Logic := preload("res://scripts/game/logic.gd")
const Content := preload("res://scripts/game/content.gd")
const Hotspots := preload("res://scripts/game/hotspots.gd")
const Cap3 := preload("res://scripts/game/logic_cap3.gd")
const Art := preload("res://scripts/ui/art.gd")
const I18n := preload("res://scripts/game/i18n.gd")

var failures := 0
var passed := 0


func _init() -> void:
	# As regras conferem mensagens em português, qualquer que seja o idioma da máquina.
	TranslationServer.set_locale("pt_BR")
	test_prologue_walkthrough()
	test_photo_rules()
	test_wrong_item()
	test_names()
	test_hints()
	test_chapter1_walkthrough()
	test_chapter2_walkthrough()
	test_chapter3_walkthrough()
	test_chapter3_rules()
	test_save_roundtrip()
	test_content()
	test_languages()
	print("%d testes ok, %d falhas" % [passed, failures])
	quit(1 if failures > 0 else 0)


func fresh():
	var gs = GameStateScript.new()
	gs.save_enabled = false
	gs.new_game()
	return gs


func test_prologue_walkthrough() -> void:
	var gs = fresh()
	check(Logic.interact(gs, "mala").get("open") == "lock", "mala fechada abre o cadeado")
	check(not Logic.try_code(gs, "mala", "123"), "código errado falha")
	check(Logic.try_code(gs, "mala", "317"), "317 abre a mala")
	check(gs.has_item("camera"), "ganha a câmera")
	check(Logic.take_photo(gs), "fotografa a bilheteria")
	Logic.go_next_view(gs)
	check(gs.view == "estacao", "seta leva à plataforma")
	check(Logic.interact(gs, "relogio").get("open") == "zoom", "relógio abre o zoom")
	Logic.take_photo(gs)
	Logic.develop(gs, "estacao")
	Logic.enter_photo(gs, "estacao")
	Logic.interact(gs, "banco")
	check(gs.has_item("bilhete"), "bilhete em 1899")
	Logic.leave_photo(gs)
	check(not Logic.chapter_complete(gs), "ainda não terminou")
	Logic.develop(gs, "bilheteria")
	Logic.enter_photo(gs, "bilheteria")
	Logic.interact(gs, "gaveta")
	check(gs.has_item("chave"), "chave em 1899")
	Logic.leave_photo(gs)
	Logic.interact(gs, "gaveta")
	check(not gs.has_flag("gaveta_aberta"), "sem selecionar a chave, não abre")
	Logic.select_item(gs, "chave")
	Logic.interact(gs, "gaveta")
	check(gs.has_item("carta") and not gs.has_item("chave"), "chave abre a gaveta e é gasta")
	check(not Logic.chapter_complete(gs), "sem chamar a carruagem, o prólogo não termina")
	check(Logic.stage(gs) == "escaninho", "próxima etapa: escaninho")

	gs.view = "bilheteria"
	var esc: Dictionary = Logic.interact(gs, "escaninhos")
	check(esc.get("open") == "choice" and esc["options"].size() == 8, "escaninhos abrem a grade de 8")
	check(Logic.choose(gs, "escaninhos", "XI").is_empty(), "escaninho errado: vazio")
	check(Logic.choose(gs, "escaninhos", "XII").get("open") == "name", "escaninho XII guarda um nome")
	check(not Logic.choose(gs, "escaninhos", "XIV").is_empty() and gs.has_item("apito"), "escaninho XIV dá o apito")

	Logic.enter_photo(gs, "bilheteria")
	Logic.interact(gs, "fogao")
	check(not gs.has_flag("telegrama_pego"), "sem a pinça, o telegrama queima")
	Logic.select_item(gs, "pinca")
	Logic.interact(gs, "fogao")
	check(gs.has_item("telegrama") and not gs.has_item("pinca"), "pinça tira o telegrama do fogo de 1899")
	Logic.leave_photo(gs)
	Logic.enter_photo(gs, "estacao")
	Logic.interact(gs, "igreja")
	check(gs.has_flag("ouviu_sino"), "ouve o sino de 1899")
	Logic.leave_photo(gs)

	check(Logic.interact(gs, "trilhos").is_empty(), "sem o apito na mão, trilhos são só cenário")
	Logic.select_item(gs, "apito")
	check(Logic.interact(gs, "trilhos").get("open") == "sequence", "apito nos trilhos abre a sequência")
	check(not Logic.try_sequence(gs, "apito", ["C", "L", "L", "C"]), "sinal errado não chama")
	check(Logic.try_sequence(gs, "apito", ["L", "C", "C", "L"]), "longo, curto, curto, longo chama a carruagem")
	check(Logic.chapter_complete(gs), "prólogo completo")
	gs.free()


func test_photo_rules() -> void:
	var gs = fresh()
	check(not Logic.take_photo(gs), "sem câmera não fotografa")
	Logic.try_code(gs, "mala", "317")
	Logic.take_photo(gs)
	check(not Logic.take_photo(gs), "não fotografa o mesmo lugar duas vezes")
	Logic.enter_photo(gs, "bilheteria")
	check(gs.era == 1924, "foto não revelada não deixa entrar")
	Logic.develop(gs, "bilheteria")
	Logic.enter_photo(gs, "bilheteria")
	check(gs.era == 1899 and not Logic.take_photo(gs), "dentro da foto não fotografa")
	Logic.go_next_view(gs)
	check(gs.view == "bilheteria", "não navega dentro da foto")
	gs.free()


func test_wrong_item() -> void:
	var gs = fresh()
	Logic.try_code(gs, "mala", "317")
	Logic.select_item(gs, "camera")
	Logic.interact(gs, "quadro")
	check(gs.selected_item == "", "item que não serve é desmarcado")
	gs.free()


func test_names() -> void:
	var gs = fresh()
	var r: Dictionary = Logic.interact(gs, "nome_peitoril")
	check(r.get("open") == "name" and gs.names_found.size() == 1, "nome escondido é encontrado")
	check(Logic.interact(gs, "nome_peitoril").is_empty() and gs.names_found.size() == 1, "nome não conta duas vezes")
	gs.free()


func test_hints() -> void:
	var gs = fresh()
	var first := Logic.next_hint(gs)
	Logic.next_hint(gs)
	Logic.next_hint(gs)
	var fourth := Logic.next_hint(gs)
	check(first.contains("1/3") and fourth.contains("3/3") and fourth.contains("3-1-7"), "dicas sobem até a solução")
	Logic.try_code(gs, "mala", "317")
	check(Logic.next_hint(gs).contains("1/3"), "nova etapa reinicia as dicas")
	gs.free()


func test_chapter1_walkthrough() -> void:
	var gs = fresh()
	Logic.start_chapter(gs, 1)
	check(gs.chapter == 1 and gs.view == "salao" and gs.plates == 3, "capítulo 1 começa no salão com 3 chapas")
	check(gs.has_item("camera") and gs.has_item("bilhete") and not gs.has_item("chave") and gs.inventory.size() == 2, "leva só a câmera e o bilhete")
	check(Logic.stage(gs) == "c1_coroa", "primeira etapa: coroa")

	var coroa: Dictionary = Logic.interact(gs, "coroa")
	check(coroa.has("action"), "coroa oferece pegar a medalha")
	Logic.zoom_action(gs, "pegar_medalha")
	check(gs.has_item("medalha_torre") and not Logic.interact(gs, "coroa").has("action"), "medalha da torre")
	check(not Logic.take_photo(gs), "salão escuro não fotografa")

	gs.view = "relogios"
	Logic.interact(gs, "gaveta_cima")
	check(not gs.has_item("fosforos"), "gaveta de cima trancada sem a chavinha")
	gs.view = "espelho"
	var flowers: Dictionary = Logic.interact(gs, "aparador")
	check(flowers.get("open") == "lock" and flowers.get("symbols", []).size() == 6, "aparador tem fechadura de flores")
	check(not Logic.try_code(gs, "aparador", "Rosa-Cravo-Lírio"), "flores fora da ordem da fita não abrem")
	check(Logic.try_code(gs, "aparador", "Lírio-Cravo-Rosa") and gs.has_item("chavinha"), "lírio, cravo, rosa: chavinha")
	gs.view = "relogios"
	Logic.select_item(gs, "chavinha")
	Logic.interact(gs, "gaveta_cima")
	check(gs.has_item("fosforos") and not gs.has_item("chavinha"), "fósforos na gaveta de cima")
	gs.view = "salao"
	Logic.select_item(gs, "fosforos")
	Logic.interact(gs, "castical")
	check(gs.has_flag("velas_acesas") and not gs.has_item("fosforos"), "fósforos acendem as velas")
	check(Logic.take_photo(gs), "com luz, fotografa o salão")

	gs.view = "espelho"
	Logic.interact(gs, "bilhete_ester")
	check(gs.has_item("bilhete_ester"), "pega o bilhete de Ester")
	Logic.take_photo(gs)
	Logic.develop(gs, "espelho")
	Logic.enter_photo(gs, "espelho")
	var mirror: Dictionary = Logic.interact(gs, "espelho")
	check(mirror.get("overlay") == "mirror" and gs.has_flag("viu_reflexo"), "reflexo de 1899")
	Logic.leave_photo(gs)

	gs.view = "relogios"
	var lock: Dictionary = Logic.interact(gs, "gaveta_meio")
	check(lock.get("digits") == 4, "gaveta do meio tem cadeado de 4 dígitos")
	check(not Logic.try_code(gs, "comoda", "8041"), "ler sem espelhar não abre")
	check(Logic.try_code(gs, "comoda", "1408"), "1408 abre a cômoda")
	check(gs.has_item("medalha_muleta") and gs.has_item("atestado"), "medalha da muleta e atestado")

	Logic.take_photo(gs)
	check(gs.plates == 0, "três fotos gastam as três chapas")
	Logic.develop(gs, "relogios")
	Logic.enter_photo(gs, "relogios")
	Logic.interact(gs, "pendulo")
	check(gs.has_item("chave_corda"), "chave de corda em 1899")
	var name_result: Dictionary = Logic.interact(gs, "gaveta_baixo")
	check(name_result.get("index") == 14, "recibo com o nome do pai")
	Logic.leave_photo(gs)

	check(Logic.interact(gs, "pendulo").is_empty(), "sem corda, o pêndulo não abre o acerto")
	Logic.select_item(gs, "chave_corda")
	check(Logic.interact(gs, "pendulo").get("open") == "clock_set", "com a chave, acerta os ponteiros")
	check(not Logic.set_clock(gs, 3, 15), "hora errada não abre")
	check(Logic.set_clock(gs, 2, 40), "2h40 abre a base")
	check(gs.has_item("medalha_sol"), "medalha do sol")

	gs.view = "salao"
	for medal in ["medalha_torre", "medalha_muleta"]:
		Logic.select_item(gs, medal)
		Logic.interact(gs, "caixao")
	check(not gs.has_flag("caixao_aberto"), "duas medalhas não bastam")
	Logic.select_item(gs, "medalha_sol")
	Logic.interact(gs, "caixao")
	check(gs.has_flag("caixao_aberto") and gs.has_item("pepita"), "três medalhas abrem o caixão")
	check(not Logic.chapter_complete(gs) and Logic.stage(gs) == "c1_porta", "falta a porta")
	gs.view = "espelho"
	Logic.interact(gs, "porta")
	check(not gs.has_flag("porta_aberta"), "porta trancada em 1924")
	Logic.enter_photo(gs, "espelho")
	Logic.interact(gs, "porta")
	check(gs.has_item("chave_porta"), "chave da porta em 1899")
	Logic.leave_photo(gs)
	Logic.select_item(gs, "chave_porta")
	Logic.interact(gs, "porta")
	check(gs.has_flag("porta_aberta") and not gs.has_item("chave_porta"), "chave de 1899 abre a porta")
	check(Logic.chapter_complete(gs) and Logic.stage(gs) == "fim", "capítulo 1 completo")
	gs.free()


func test_chapter2_walkthrough() -> void:
	var gs = fresh()
	Logic.start_chapter(gs, 2)
	check(gs.chapter == 2 and gs.view == "balcao" and gs.plates == 3, "capítulo 2 começa no balcão com 3 chapas")
	check(gs.inventory == ["camera"], "só a câmera segue para a botica")
	check(Logic.stage(gs) == "c2_receita", "primeira etapa: receita")

	gs.view = "laboratorio"
	Logic.interact(gs, "receita")
	check(gs.has_item("receita"), "página arrancada")
	gs.view = "herbario"
	var lock: Dictionary = Logic.interact(gs, "armario")
	check(lock.get("open") == "lock" and lock.get("digits") == 4, "armário com cadeado de 4 letras")
	check(not Logic.try_code(gs, "armario", "A-M-T-P"), "iniciais em português não abrem")
	Logic.take_photo(gs)
	Logic.develop(gs, "herbario")
	Logic.enter_photo(gs, "herbario")
	check(Logic.interact(gs, "herbario_livro").get("overlay") == "paper", "herbário de 1899 traduz para o latim")
	Logic.leave_photo(gs)
	check(Logic.try_code(gs, "armario", "L-E-T-E") and gs.has_item("atestado_branco"), "LETE abre o armário")

	gs.view = "balcao"
	check(Logic.interact(gs, "balanca").get("open") == "balance", "balança abre o painel")
	check(Logic.try_balance(gs, [20, 10, 5]) == -1, "35 g: pende para o frasco")
	check(Logic.try_balance(gs, [50]) == 1, "50 g: pende para os pesos")
	Logic.take_photo(gs)
	Logic.develop(gs, "balcao")
	Logic.enter_photo(gs, "balcao")
	check(Logic.interact(gs, "balanca").get("overlay") == "paper" and gs.has_flag("viu_rotulo"), "rótulo de 1899: 37 gr")
	Logic.leave_photo(gs)
	check(Logic.try_balance(gs, [20, 10, 5, 2]) == 0 and gs.has_item("chave_escrivaninha"), "37 g equilibra e dá a chave")

	gs.view = "laboratorio"
	check(Logic.interact(gs, "almofariz").is_empty(), "almofariz sem pilão")
	Logic.select_item(gs, "chave_escrivaninha")
	Logic.interact(gs, "escrivaninha")
	check(gs.has_item("atestados") and gs.has_item("mao_pilao"), "escrivaninha: 31 atestados e mão de pilão")
	Logic.select_item(gs, "mao_pilao")
	check(Logic.interact(gs, "almofariz").get("open") == "mortar", "pilão no almofariz abre a receita")
	Logic.take_photo(gs)
	Logic.develop(gs, "laboratorio")
	Logic.enter_photo(gs, "laboratorio")
	Logic.interact(gs, "registro")
	Logic.interact(gs, "xicara")
	check(gs.has_flag("viu_registro") and gs.has_flag("passado_resiste"), "registro de 1899 e a xícara que se enche de novo")
	Logic.leave_photo(gs)
	check(not Logic.try_mortar(gs, ["Erythrina", "Lactuca", "Tilia", "Eschscholzia"], 3), "ordem errada não serve")
	check(not Logic.try_mortar(gs, ["Lactuca", "Erythrina", "Tilia", "Eschscholzia"], 2), "dose errada não serve")
	check(Logic.try_mortar(gs, ["Lactuca", "Erythrina", "Tilia", "Eschscholzia"], 3), "receita certa faz o chá")
	check(Logic.chapter_complete(gs) and Logic.stage(gs) == "fim", "capítulo 2 completo")
	gs.free()


func test_chapter3_walkthrough() -> void:
	var gs = fresh()
	Logic.start_chapter(gs, 3)
	check(gs.chapter == 3 and gs.view == "costura" and gs.plates == 3, "capítulo 3 começa na mesa da máquina com 3 chapas")
	check(gs.inventory == ["camera"], "só a câmera segue para o quarto de costura")
	check(gs.has_flag("cha_pronto") and gs.has_flag("caixao_aberto"), "começar pelo menu conta os capítulos anteriores")
	check(Logic.stage(gs) == "c3_tesoura", "primeira etapa: tesoura")

	Logic.interact(gs, "cesto")
	check(gs.has_item("tesoura"), "tesoura no cesto")
	check(Logic.interact(gs, "caixa_carreteis").get("open") == "zoom" and gs.has_flag("viu_tampa"), "sem o carretel amarelo, a caixa só mostra a tampa")
	Logic.go_next_view(gs)
	check(gs.view == "manequim", "seta leva ao manequim")
	check(Logic.interact(gs, "manequim").is_empty(), "sem a tesoura, o vestido não abre")
	Logic.take_photo(gs)
	Logic.develop(gs, "manequim")
	Logic.enter_photo(gs, "manequim")
	check(Logic.interact(gs, "molde").get("overlay") == "paper" and gs.has_flag("viu_molde"), "molde de 1899")
	Logic.leave_photo(gs)
	Logic.select_item(gs, "tesoura")
	var pockets: Dictionary = Logic.interact(gs, "manequim")
	check(pockets.get("open") == "choice" and pockets.get("options").size() == 6, "tesoura no vestido abre as seis costuras")
	check(Logic.choose(gs, "bolsos", "Peito, à esquerda").is_empty() and not gs.has_flag("bolso_aberto"), "o lado de quem olha não é o do coração")
	check(not Logic.choose(gs, "bolsos", "Peito, à direita").is_empty(), "peito, à direita: bolso secreto")
	check(gs.has_item("carretel_amarelo") and gs.has_item("passagem") and not gs.has_item("tesoura"), "carretel amarelo e passagem; tesoura sai")

	Logic.go_next_view(gs)
	check(gs.view == "bastidor", "seta leva ao manto")
	Logic.interact(gs, "bau")
	check(not gs.has_flag("bau_aberto"), "baú trancado")
	Logic.take_photo(gs)
	Logic.develop(gs, "bastidor")
	Logic.enter_photo(gs, "bastidor")
	check(Logic.interact(gs, "dechado").get("overlay") == "paper" and gs.has_flag("viu_dechado"), "dechado de 1899 com as etiquetas")
	Logic.leave_photo(gs)

	gs.view = "costura"
	check(Logic.interact(gs, "caixa_carreteis").get("open") == "spools", "com o carretel amarelo, a caixa abre o painel")
	check(Cap3.spools_available(gs).has("Amarelo"), "o amarelo aparece entre os carretéis")
	check(not Logic.try_spools(gs, ["Marfim", "Carmim"]), "faltando carretéis não abre")
	check(not Logic.try_spools(gs, ["Carmim", "Marfim", "Amarelo", "Musgo", "Anil"]), "ordem errada não abre")
	check(Logic.try_spools(gs, ["Marfim", "Carmim", "Amarelo", "Musgo", "Anil"]) and gs.has_item("chave_bau"), "ordem do dechado dá a chave do baú")
	check(not gs.has_item("carretel_amarelo"), "carretel amarelo fica na caixa")

	gs.view = "bastidor"
	Logic.select_item(gs, "chave_bau")
	Logic.interact(gs, "bau")
	check(gs.has_flag("bau_aberto") and gs.has_item("vestido_menina"), "chave abre o baú: vestidinho")
	check(not Logic.chapter_complete(gs) and Logic.stage(gs) == "c3_manto", "falta o manto")
	var mantle: Dictionary = Logic.interact(gs, "manto")
	check(mantle.get("overlay") == "mantle" and gs.has_flag("leu_manto"), "manto com as letras amarelas")

	gs.view = "costura"
	Logic.take_photo(gs)
	Logic.develop(gs, "costura")
	Logic.enter_photo(gs, "costura")
	var girl: Dictionary = Logic.interact(gs, "sob_mesa")
	check(girl.get("open") == "zoom" and gs.has_flag("viu_menina"), "debaixo da mesa de 1899: a menina")
	Logic.zoom_action(gs, "c3_mao")
	check(gs.has_flag("passado_resiste_menina"), "a mão atravessa a toalha: o passado resiste")
	check(not Logic.chapter_complete(gs), "dentro da foto o capítulo não termina")
	Logic.leave_photo(gs)
	check(Logic.chapter_complete(gs) and Logic.stage(gs) == "fim", "capítulo 3 completo")
	gs.free()


func test_chapter3_rules() -> void:
	var gs = fresh()
	Logic.start_chapter(gs, 3)
	Logic.enter_photo(gs, "costura")
	gs.photos["costura"] = "developed"
	Logic.enter_photo(gs, "costura")
	Logic.interact(gs, "sob_mesa")
	check(not gs.has_flag("viu_menina"), "antes de ler o manto, a toalha só se mexe")
	gs.free()
	var names: Array = Cap3.first_names()
	check(names.size() == 31 and names[0] == "José" and names[30] == "Cândido", "31 primeiros nomes no manto")
	var marks: Array = Cap3.mantle_marks()
	var message := ""
	var last := -1
	var increasing := true
	for m in marks:
		message += names[m[0]][m[1]].to_upper()
		increasing = increasing and m[0] > last
		last = m[0]
	check(message == "SOBAMESA" and increasing, "letras amarelas, na ordem dos nomes, dizem SOB A MESA")
	check(Cap3.spool_solution() == ["Marfim", "Carmim", "Amarelo", "Musgo", "Anil"], "tampa + dechado = marfim, carmim, amarelo, musgo, anil")
	check(Cap3.POCKETS.has(Cap3.SECRET_POCKET) and Cap3.POCKET_CELLS.size() == Cap3.POCKETS.size(), "seis costuras, cada uma com a sua área")


func test_save_roundtrip() -> void:
	var gs = fresh()
	gs.save_enabled = true
	gs.save_path = "user://teste_save.json"
	Logic.start_chapter(gs, 1)
	Logic.interact(gs, "nome_cavalete")
	var other = GameStateScript.new()
	other.save_path = "user://teste_save.json"
	check(other.load_game(), "carrega o salvamento")
	check(other.chapter == 1 and other.names_found == [4] and other.has_item("bilhete"), "capítulo, nomes e itens voltam iguais")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://teste_save.json"))
	gs.free()
	other.free()


func test_content() -> void:
	var stages := ["mala", "fotografar", "revelar", "bilhete", "chave", "gaveta", "escaninho", "telegrama", "sino", "apito",
		"c1_coroa", "c1_aparador", "c1_fosforos", "c1_velas", "c1_espelho", "c1_comoda", "c1_corda", "c1_pendulo", "c1_caixao",
		"c1_porta", "c2_receita", "c2_herbario", "c2_balanca", "c2_escrivaninha", "c2_dose", "c2_cha",
		"c3_tesoura", "c3_molde", "c3_bolso", "c3_dechado", "c3_carreteis", "c3_bau", "c3_manto", "c3_menina", "fim"]
	for s in stages:
		check(Content.HINTS.has(s) and Content.HINTS[s].size() == 3, "3 dicas para " + s)
	var ids := {}
	for view in Hotspots.HOTSPOTS:
		check(Content.VIEWS.has(view), "vista %s registrada" % view)
		for h in Hotspots.HOTSPOTS[view]:
			ids[h["id"]] = true
			var r: Rect2 = h["rect"]
			check(r.end.y <= 920 and r.end.x <= 1920, "%s/%s fica acima da barra de inventário" % [view, h["id"]])
	for item in Content.ITEM_TARGETS:
		check(Content.ITEMS.has(item), "item %s existe" % item)
		for target in Content.ITEM_TARGETS[item]:
			check(ids.has(target), "alvo %s existe" % target)
	for spot in Content.NAME_SPOTS:
		check(ids.has(spot), "ponto de nome %s existe" % spot)
	check(Content.MINERS.size() == 31, "31 mineiros")
	var used := {}
	for spot in Content.NAME_SPOTS:
		used[Content.NAME_SPOTS[spot][0]] = true
	check(used.size() == Content.NAME_SPOTS.size(), "cada ponto de nome guarda um mineiro diferente")


## Todo texto de jogo (itens, dicas, vistas, mineiros) tem tradução em cada idioma,
## e as imagens com texto pintado trocam para a versão em inglês fora do português.
func test_languages() -> void:
	var texts: Array = []
	for id in Content.ITEMS:
		for key in ["name", "desc", "back"]:
			if Content.ITEMS[id].has(key):
				texts.append(Content.ITEMS[id][key])
	for stage in Content.HINTS:
		texts.append_array(Content.HINTS[stage])
	for view in Content.VIEWS:
		texts.append(Content.VIEWS[view]["title"])
	for c in Content.CHAPTERS:
		texts.append(Content.CHAPTERS[c]["title"])
	for spot in Content.NAME_SPOTS:
		texts.append(Content.NAME_SPOTS[spot][1])
	# Iguais ao português por natureza (nome de planta, nome próprio).
	var same_ok := ["Mulungu"]
	for l in I18n.LANGUAGES:
		var code: String = l[0]
		if code == "pt_BR":
			continue
		TranslationServer.set_locale(code)
		var missing := 0
		for t in texts:
			if TranslationServer.translate(t) == t and not same_ok.has(t):
				missing += 1
				if missing <= 3:
					print("  sem tradução (%s): %s" % [code, t])
		check(missing == 0, "%s: itens, dicas, vistas e capítulos traduzidos" % code)
		for m in Content.MINERS:
			check(TranslationServer.translate(m).split(", ").size() >= 3, "%s: mineiro no formato nome, idade, ofício" % code)
		check(I18n.f("Nome %d de 31: %s.", [3, "x"]).contains("3"), "%s: molde com número" % code)
		var art := Art.load_art("coroa_zoom")
		check(art != null and art.resource_path.ends_with("coroa_zoom_en.jpg"), "%s: coroa com fita em inglês" % code)
		check(I18n.is_cjk(code) == (I18n.cjk_font(code) != null), "%s: fonte de apoio" % code)
	TranslationServer.set_locale("pt_BR")
	check(Content.item_name("camera") == "Câmera", "português volta ao original")
	check(Art.load_art("coroa_zoom").resource_path.ends_with("coroa_zoom.jpg"), "coroa em português")


func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failures += 1
		printerr("FALHOU: " + label)
