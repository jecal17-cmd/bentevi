extends SceneTree
## Testes das regras do jogo:
##   godot --headless -s tests/run_tests.gd

const GameStateScript := preload("res://scripts/game/game_state.gd")
const Logic := preload("res://scripts/game/logic.gd")
const Content := preload("res://scripts/game/content.gd")
const Hotspots := preload("res://scripts/game/hotspots.gd")
const Cap3 := preload("res://scripts/game/logic_cap3.gd")
const Cap4 := preload("res://scripts/game/logic_cap4.gd")
const Cardan := preload("res://scripts/game/cardan.gd")
const Art := preload("res://scripts/ui/art.gd")
const I18n := preload("res://scripts/game/i18n.gd")
const StoreScript := preload("res://scripts/game/store.gd")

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
	test_chapter4_walkthrough()
	test_chapter4_rules()
	test_chapter5_walkthrough()
	test_chapter5_rules()
	test_epilogo_walkthrough()
	test_review_adjustments()
	test_save_roundtrip()
	test_content()
	test_art_patches()
	test_closing_video()
	test_languages()
	test_store()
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
	check(Logic.choose(gs, "escaninhos", "XIV").is_empty() and not gs.has_item("apito"), "sem ver o 14 no verso, o XIV é de outro passageiro")
	gs.set_flag("verso_bilhete")  # o painel de item marca isto ao virar o bilhete
	check(not Logic.choose(gs, "escaninhos", "XIV").is_empty() and gs.has_item("apito"), "escaninho XIV dá o apito")

	# 0.7.8: o toque no telegrama (à esquerda do fogão, na porta aberta) abre o fogão,
	# e não o nome escondido. O último ponto da lista fica por cima.
	var topo := ""
	for h in Content.hotspots_for("bilheteria", 1899, gs):
		if h["rect"].has_point(Vector2(1610, 745)):
			topo = h["id"]
	check(topo == "fogao", "toque no telegrama em 1899 abre o fogão")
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
	check(not Logic.chapter_complete(gs), "sem a resposta de Augusto, o capítulo 2 não acaba (0.8.0)")

	# Ramo novo (0.8.0): tabela de vidros, frasco de arsênico e a tinta de limão.
	gs.view = "balcao"
	Logic.interact(gs, "tabela_vidros")
	check(not gs.has_flag("leu_tabela_vidros"), "em 1924 a tabela de vidros está mofada")
	var tray: Dictionary = Logic.interact(gs, "bandeja")
	check(tray.get("open") == "choice" and tray.get("options").size() == 8, "bandeja com 8 frascos")
	check(Logic.choose(gs, "frascos", "Quinto frasco").is_empty() and not gs.has_flag("frasco_lacrado"), "só losangos: o contraveneno, não serve")
	check(Logic.choose(gs, "frascos", "Oitavo frasco").is_empty() and not gs.has_flag("frasco_lacrado"), "sem a tabela de vidros, o relevo não diz nada")
	Logic.enter_photo(gs, "balcao")
	check(Logic.interact(gs, "tabela_vidros").get("overlay") == "paper" and gs.has_flag("leu_tabela_vidros"), "tabela de vidros legível em 1899")
	Logic.leave_photo(gs)
	check(Logic.choose(gs, "frascos", "Oitavo frasco").get("close") == true and gs.has_item("bilhete_jm"), "caneluras e losangos: o arsênico e o bilhete do coronel")
	gs.view = "laboratorio"
	Logic.select_item(gs, "bilhete_jm")
	Logic.interact(gs, "alambique")
	check(not gs.has_flag("leu_resposta"), "o alambique de 1924 está frio")
	Logic.enter_photo(gs, "laboratorio")
	Logic.select_item(gs, "bilhete_jm")
	Logic.interact(gs, "alambique")
	check(gs.has_flag("leu_resposta") and gs.has_item("bilhete_jm_lido") and not gs.has_item("bilhete_jm"), "o calor revela a resposta de Augusto")
	Logic.leave_photo(gs)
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
	check(Logic.choose(gs, "bolsos", "Peito, à sua esquerda").is_empty() and not gs.has_flag("bolso_aberto"), "o lado de quem olha não é o do coração")
	check(not Logic.choose(gs, "bolsos", "Peito, à sua direita").is_empty(), "peito, à sua direita: bolso secreto")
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


func test_chapter4_walkthrough() -> void:
	var gs = fresh()
	Logic.start_chapter(gs, 4)
	check(gs.chapter == 4 and gs.view == "nave" and gs.plates == 3, "capítulo 4 começa no altar com 3 chapas")
	check(gs.inventory == ["camera"], "só a câmera segue para a capela")
	check(gs.has_flag("viu_menina") and gs.has_flag("cha_pronto"), "começar pelo menu conta os capítulos anteriores")
	check(Logic.stage(gs) == "c4_porta", "primeira etapa: porta do campanário")

	# Porta do campanário: vista travada até a chave sair por baixo da porta.
	Logic.go_view(gs, "prev")
	check(gs.view == "nave", "campanário trancado: a seta não entra")
	Logic.interact(gs, "bancos")
	Logic.interact(gs, "castical_nave")
	check(gs.has_item("folheto") and gs.has_item("apagador"), "folheto e apagador no altar")
	Logic.select_item(gs, "apagador")
	Logic.interact(gs, "porta_campanario")
	check(gs.has_item("apagador") and not gs.has_flag("chave_no_papel"), "sem o papel embaixo, Lúcia não empurra a chave")
	Logic.select_item(gs, "folheto")
	Logic.interact(gs, "porta_campanario")
	Logic.select_item(gs, "apagador")
	Logic.interact(gs, "porta_campanario")
	check(gs.has_flag("chave_no_papel"), "a chave cai no folheto")
	Logic.interact(gs, "porta_campanario")
	check(gs.has_flag("campanario_aberto") and Logic.stage(gs) == "c4_tabela", "puxar o folheto abre o campanário")
	Logic.go_view(gs, "prev")
	check(gs.view == "coro", "a seta agora entra no campanário")

	# Ramo A: tabela, cordas, dobre, mineiro.
	Logic.interact(gs, "tabela")
	check(not gs.has_flag("leu_tabela"), "em 1924 a tabela está mofada")
	check(Logic.take_photo(gs), "fotografa o campanário")
	Logic.develop(gs, "coro")
	Logic.enter_photo(gs, "coro")
	check(Logic.interact(gs, "tabela").get("overlay") == "paper" and gs.has_flag("leu_tabela"), "tabela de sinais de 1899")
	check(Logic.interact(gs, "cordas").get("open") == "zoom" and gs.has_flag("leu_bilhete_cordas"), "em 1899 as cordas estão amarradas, com o bilhete do coronel")
	Logic.leave_photo(gs)
	check(Logic.interact(gs, "viga").get("overlay") == "ropes", "a viga mostra o caminho das cordas")
	var ropes: Dictionary = Logic.interact(gs, "cordas")
	check(ropes.get("open") == "lock" and ropes.get("symbols") == Cap4.BELLS, "antes de saber qual é qual, as cordas pedem os sinos")
	check(not Logic.try_code(gs, "cordas", "Grande-Médio-Pequeno"), "sem seguir as cordas, a ordem óbvia está errada")
	check(Logic.try_code(gs, "cordas", "Grande-Pequeno-Médio"), "esquerda grande, meio pequeno, direita médio")
	check(Logic.interact(gs, "cordas").get("open") == "sequence", "com as cordas marcadas, os sinos abrem")
	check(not Logic.try_sequence(gs, "sinos", ["Grande", "Grande", "Grande", "Médio", "Pequeno"]), "médio antes do pequeno não é o dobre")
	check(Logic.try_sequence(gs, "sinos", Cap4.DOBRE) and gs.has_item("cabeca"), "dobre pelos 31: a cabeça cai do sino")

	gs.view = "nave"
	check(Logic.interact(gs, "mineiro").get("open") == "choice", "o mineiro abre os encaixes")
	check(Logic.choose(gs, "mineiro", "Bota com espora").is_empty() and not gs.has_flag("perna_posta"), "a bota com espora não é dele")
	Logic.take_photo(gs)
	Logic.develop(gs, "nave")
	Logic.enter_photo(gs, "nave")
	var miner_1899: Dictionary = Logic.interact(gs, "mineiro")
	check(miner_1899.get("art") == "mineiro_zoom_1899" and gs.has_flag("viu_mineiro_1899"), "o mineiro inteiro em 1899")
	check(str(miner_1899.get("caption", "")).contains("picareta") and not miner_1899.has("data"), "a lista do mineiro vai na legenda, não escrita na parede")
	check(Logic.interact(gs, "tabua_votiva").get("overlay") == "paper" and gs.has_flag("leu_tabua"), "tábua votiva de Tomás Vaz")
	check(Logic.interact(gs, "parede_milagres").get("data", {}).get("lines", []).size() == 7, "a parede de 1899 tem sete ex-votos")
	Logic.leave_photo(gs)
	Logic.choose(gs, "mineiro", "Braço erguendo a picareta")
	Logic.choose(gs, "mineiro", "Perna com a botina remendada")
	check(not gs.has_flag("mineiro_montado"), "sem a cabeça, o mineiro não fica de pé")
	Logic.select_item(gs, "cabeca")
	Logic.interact(gs, "mineiro")
	check(gs.has_flag("mineiro_montado") and gs.has_item("chave_cruz") and not gs.has_item("cabeca"), "mineiro inteiro: chave da cruz")

	# Ramo C: o ex-voto novo e o batismo.
	var wall: Dictionary = Logic.interact(gs, "parede_milagres")
	check(wall.get("open") == "choice" and wall.get("options").size() == 8, "a parede de 1924 tem oito ex-votos")
	check(Logic.choose(gs, "ex_votos", "Casinha de madeira").is_empty(), "a casinha já estava lá")
	gs.flags.erase("viu_parede_1899")
	check(Logic.choose(gs, "ex_votos", "Boneca de madeira").is_empty() and not gs.has_item("boneca"), "sem a parede de 1899, não dá para saber o que chegou depois")
	gs.set_flag("viu_parede_1899")
	check(not Logic.choose(gs, "ex_votos", "Boneca de madeira").is_empty() and gs.has_item("boneca"), "a boneca não estava lá em 1899")
	gs.view = "confessionario"
	var years: Dictionary = Logic.interact(gs, "comoda_paramentos")
	check(years.get("open") == "choice" and years.get("options").has("1891"), "Livro de Batismos: escolhe o ano")
	var months: Dictionary = Logic.choose(gs, "batismo_ano", "1892")
	check(months.get("id") == "batismo_mes_1892", "o ano leva aos meses")
	check(Logic.choose(gs, "batismo_mes_1892", "Dezembro").is_empty(), "dezembro de 1892: ela teria 6 anos")
	check(Logic.choose(gs, "batismo_mes_1891", "Novembro").is_empty(), "novembro de 1891 não é o dia da santa")
	check(Logic.choose(gs, "batismo_mes_1891", "Dezembro").get("overlay") == "paper" and gs.has_flag("batismo_lido"), "dezembro de 1891: o batismo de Lúcia")

	# Ramo B: voz, exame, tombo, portinhola, grade, cruz.
	Logic.take_photo(gs)
	check(gs.plates == 0, "três vistas, três chapas")
	Logic.develop(gs, "confessionario")
	Logic.enter_photo(gs, "confessionario")
	var voice: Dictionary = Logic.interact(gs, "cortina")
	check(voice.has("action") and gs.has_flag("ouviu_voz"), "a voz do coronel em 1899")
	Logic.zoom_action(gs, "c4_cortina")
	check(gs.has_flag("passado_resiste_cortina"), "a cortina não se move: o passado resiste")
	check(Logic.interact(gs, "nome_proclamas").get("index") == 18, "proclamas de Severino Matos")
	Logic.leave_photo(gs)
	check(Logic.interact(gs, "genuflexorio").get("open") == "tabs", "genuflexório abre as abas")
	check(not Logic.try_tabs(gs, "exame", ["V", "X", "VIII"]), "cobiçar é desejo, não feito")
	check(Logic.try_tabs(gs, "exame", ["VIII", "V", "VII"]) and gs.has_item("chave_fecho"), "V, VII e VIII em qualquer ordem")
	gs.view = "coro"
	Logic.interact(gs, "estante")
	check(not gs.has_flag("tombo_aberto"), "Livro de Tombo fechado sem a chave")
	Logic.select_item(gs, "chave_fecho")
	var page: Dictionary = Logic.interact(gs, "estante")
	check(page.get("overlay") == "paper" and gs.has_flag("leu_tombo"), "a chave do fecho abre o Livro de Tombo")
	gs.view = "confessionario"
	Logic.interact(gs, "portinhola")
	check(not gs.has_flag("portinhola_aberta"), "portinhola trancada")
	Logic.select_item(gs, "chave_cruz")
	Logic.interact(gs, "portinhola")
	check(gs.has_flag("portinhola_aberta") and gs.has_item("grade"), "a chave da cruz abre a portinhola: a grade")
	check(Logic.interact(gs, "portinhola").get("index") == 19, "Belmiro Castro por dentro da portinhola")
	gs.view = "coro"
	Logic.select_item(gs, "grade")
	check(Logic.interact(gs, "estante").get("open") == "grade", "grade sobre a página")
	check(not Logic.try_grade(gs, 1), "com a cruz de lado, só palavras soltas")
	check(Logic.try_grade(gs, 4) and gs.has_flag("leu_grade"), "cruz para cima: a frase aparece")
	gs.view = "nave"
	Logic.interact(gs, "cruz_altar")
	check(not gs.has_flag("nicho_aberto"), "a cruz do altar não cede")
	gs.view = "confessionario"
	check(not Logic.chapter_complete(gs), "sem a carta, o capítulo não termina")
	Logic.interact(gs, "cruz_lorena")
	check(gs.has_flag("nicho_aberto") and gs.has_item("carta_coronel"), "a cruz de duas travessas: a carta do coronel")
	check(Logic.chapter_complete(gs) and Logic.stage(gs) == "fim", "capítulo 4 completo")
	gs.free()


func test_chapter4_rules() -> void:
	check(Cap4.DOBRE.count("Grande") == 3 and Cap4.DOBRE.count("Pequeno") == 1 and Cap4.DOBRE.back() == "Médio", "dobre: 3 dezenas, 1 unidade, o médio fecha")
	check(Cap4.BAPTISM_YEAR == 1899 - 8 and Cap4.BAPTISM_MONTH == "Dezembro", "nascida em 4/12, tinha 7 anos em 14/08/1899: dezembro de 1891")
	check(Cap4.EXAME == ["V", "VII", "VIII"] and Cap4.COMMANDMENTS.size() == 10, "dez mandamentos, três culpas")
	check(Cap4.EX_VOTOS.has(Cap4.NEW_EX_VOTO) and Cap4.MINER_PARTS.has(Cap4.RIGHT_ARM) and Cap4.MINER_PARTS.has(Cap4.RIGHT_LEG), "respostas estão entre as opções")
	# A grade, com a cruz para cima, mostra a frase na ordem de leitura; girada, não.
	var grille = Cardan.new(Cap4.TOMBO_PAGE)
	check(grille.holes.size() == 8, "oito furos na grade")
	check(" ".join(grille.visible_words(0)).to_upper().replace(".", "") == Cap4.GRADE_MESSAGE.replace(".", ""), "cruz para cima: A ORDEM FOI DELE ESTÁ ATRÁS DA CRUZ")
	for k in [1, 2, 3]:
		check(grille.visible_words(k) != grille.visible_words(0), "girada %d vez(es), a grade mostra outras palavras" % k)
	var gs = fresh()
	Logic.start_chapter(gs, 4)
	check(Logic.next_hint(gs).contains("1/3"), "dicas do capítulo 4")
	gs.free()


## Ajustes aprovados na revisão de 29/11/2026.
func test_review_adjustments() -> void:
	var gs = fresh()
	Logic.start_chapter(gs, 1)
	Logic.zoom_action(gs, "pegar_medalha")
	check(Logic.stage(gs) == "c1_espelho", "Cap. 1: depois da coroa, as dicas levam ao espelho")
	gs.free()
	gs = fresh()
	Logic.start_chapter(gs, 3)
	gs.set_flag("leu_manto")
	gs.photos["costura"] = "developed"
	Logic.enter_photo(gs, "costura")
	Logic.interact(gs, "sob_mesa")
	check(not gs.has_flag("viu_menina"), "Cap. 3: sem o baú aberto, a menina ainda não aparece")
	gs.free()
	check(Content.item_name("passagem") == "Canhoto da passagem", "no bolso de Celeste fica o canhoto")


func test_chapter5_walkthrough() -> void:
	var gs = fresh()
	Logic.start_chapter(gs, 5)
	check(gs.chapter == 5 and gs.view == "bocamina" and gs.plates == 3, "capítulo 5 começa na boca da mina com 3 chapas")
	check(gs.inventory == ["camera", "carta_coronel"], "a carta do coronel segue para a mina")
	check(gs.has_flag("nicho_aberto") and gs.has_flag("leu_resposta"), "começar pelo menu conta os capítulos anteriores")
	check(Logic.stage(gs) == "c5_pe_de_cabra", "primeira etapa: pé de cabra")

	# Entrada.
	Logic.go_view(gs, "prev")
	check(gs.view == "bocamina", "grade fechada: a seta não entra na galeria")
	Logic.interact(gs, "boca")
	check(not gs.has_flag("tabuas_soltas"), "sem ferramenta, as tábuas ficam")
	Logic.interact(gs, "vagonete")
	Logic.select_item(gs, "pe_de_cabra")
	Logic.interact(gs, "boca")
	check(gs.has_flag("tabuas_soltas") and gs.has_item("pe_de_cabra"), "pé de cabra solta as tábuas e fica no inventário")
	Logic.interact(gs, "boca")
	check(gs.has_item("chave_grade") and gs.has_item("retalho"), "a linha amarela traz a chave e o retalho")
	Logic.select_item(gs, "chave_grade")
	Logic.interact(gs, "boca")
	check(gs.has_flag("grade_aberta") and Logic.stage(gs) == "c5_carbureto", "grade aberta")
	Logic.go_view(gs, "prev")
	check(gs.view == "galeria", "a seta entra na galeria")
	check(not Logic.take_photo(gs) and gs.plates == 3, "sem luz, a galeria não se fotografa e a chapa não se gasta")
	Logic.interact(gs, "boca_2")
	check(not gs.has_flag("boca_certa"), "no escuro, nada")

	# Ramo A: a luz.
	gs.view = "escritorio"
	Logic.interact(gs, "lata")
	check(not gs.has_item("carbureto"), "o carbureto de 1924 virou cal")
	Logic.interact(gs, "lamparinas")
	check(gs.has_item("lamparina"), "lamparina seca")
	check(Logic.take_photo(gs), "fotografa o escritório")
	Logic.develop(gs, "escritorio")
	Logic.enter_photo(gs, "escritorio")
	Logic.interact(gs, "lata")
	check(gs.has_item("carbureto"), "carbureto novo de 1899")
	Logic.interact(gs, "livro_ponto")
	check(gs.has_flag("leu_escala"), "escala da noite")
	var ledger: Dictionary = Logic.interact(gs, "livro_paiol")
	check(ledger.get("overlay") == "paper" and gs.has_flag("leu_paiol"), "livro do paiol legível")
	var audit: Dictionary = Logic.interact(gs, "livro_paiol")
	check(audit.get("open") == "choice", "depois de ler, apontar a linha")
	check(Logic.choose(gs, "paiol", "13/08").is_empty(), "13/08 fecha")
	check(Logic.choose(gs, "paiol", "14/08, 2h45").get("close") == true and gs.has_flag("auditoria_ok"), "14/08, 2h45 não fecha")
	Logic.interact(gs, "mapa_mesa")
	check(gs.has_flag("leu_mapa"), "mapa verdadeiro")
	Logic.leave_photo(gs)

	gs.view = "bocamina"
	check(Logic.take_photo(gs), "fotografa a boca da mina")
	Logic.develop(gs, "bocamina")
	Logic.enter_photo(gs, "bocamina")
	check(Logic.interact(gs, "regulamento").get("overlay") == "paper" and gs.has_flag("leu_regulamento"), "regulamento das lamparinas")
	check(Logic.interact(gs, "quadro").get("open") == "zoom", "quadro de 1899 em zoom")
	Logic.leave_photo(gs)
	Logic.select_item(gs, "lamparina")
	var lamp: Dictionary = Logic.interact(gs, "bica")
	check(lamp.get("open") == "sequence", "lamparina na bica abre a montagem")
	check(not Logic.try_sequence(gs, "lamparina", ["agua_baixo", "carb_cima", "gotejador", "pederneira"]) and gs.has_item("carbureto"), "ordem errada: nada se perde")
	check(not Logic.try_sequence(gs, "lamparina", ["carb_baixo", "agua_cima", "pederneira", "gotejador"]), "pederneira antes do chiado")
	check(Logic.try_sequence(gs, "lamparina", ["carb_baixo", "agua_cima", "gotejador", "pederneira"]) and gs.has_item("lamparina_acesa"), "lamparina acesa")

	# Ramo B: o pai.
	var board: Dictionary = Logic.interact(gs, "quadro")
	check(board.get("open") == "choice" and board.get("options").size() == 40 and board.get("cells").size() == 40, "quadro com 40 ganchos")
	check(Logic.choose(gs, "quadro", "7").is_empty(), "gancho 7: a chapa está lá")
	check(Logic.choose(gs, "quadro", "3").is_empty(), "gancho 3: estava na escala")
	check(Logic.choose(gs, "quadro", "14").get("close") == true and gs.has_flag("pai_entrou"), "gancho 14: fora da escala")
	Logic.interact(gs, "relogio_ponto")
	check(gs.has_item("cartao_14"), "cartão 14 do relógio de ponto")

	# Ramo C: a perícia.
	gs.view = "escritorio"
	Logic.interact(gs, "rolo_pavio")
	check(gs.has_flag("leu_rotulo"), "rótulo do pavio")
	var clock: Dictionary = Logic.interact(gs, "relogio_escritorio")
	check(clock.get("open") == "clock_set" and clock.get("id") == "escritorio", "relógio do escritório")
	check(not Logic.set_clock(gs, 3, 17, "escritorio"), "3h17 não é a hora do último fogo")
	check(Logic.set_clock(gs, 3, 0, "escritorio") and gs.has_item("chave_mesa"), "3h00 dá a chave da mesa")
	check(gs.has_flag("pai_sabia"), "pavio às 3h00 e cartão às 3h01: ele sabia")
	Logic.select_item(gs, "chave_mesa")
	Logic.interact(gs, "gaveta_mesa")
	check(gs.has_item("apolice") and gs.has_item("recibo"), "apólice e recibo na gaveta")
	check(Logic.interact(gs, "gaveta_mesa").get("open") == "choice", "perícia: escolher a cláusula")
	check(Logic.choose(gs, "clausula", "I · Desabamento").is_empty(), "cláusula I não muda nada")
	check(Logic.choose(gs, "clausula", "IV · Sinistro provocado").get("close") == true and gs.has_flag("clausula_ok"), "cláusula IV")

	# A galeria.
	gs.view = "galeria"
	var escura: Array = Hotspots.ART_VARIANTS.filter(func(v): return v["view"] == "galeria" and v.get("unless", "") == "lamparina_acesa")
	check(escura.size() == 1 and escura[0]["art"] == "galeria_1924_escura" and Art.load_art("galeria_1924_escura") != null, "galeria de 1924 pintada no escuro até a lamparina acender")
	Logic.interact(gs, "boca_1")
	Logic.select_item(gs, "pe_de_cabra")
	Logic.interact(gs, "boca_3")
	check(not gs.has_flag("boca_certa"), "Galeria III: a chama fica de pé, Lúcia não arranca às cegas")
	Logic.select_item(gs, "pe_de_cabra")
	var travessa: Dictionary = Logic.interact(gs, "boca_2")
	check(gs.has_flag("boca_certa") and travessa.get("action", {}).get("id") == "c5_chapa", "Galeria II: a travessa e as chapas")
	Logic.zoom_action(gs, "c5_chapa")
	check(gs.has_item("chapa_14") and gs.has_flag("chapas_achadas"), "chapa 14")
	check(Logic.take_photo(gs), "com a lamparina, a galeria se fotografa")
	Logic.develop(gs, "galeria")
	Logic.enter_photo(gs, "galeria")
	check(Logic.interact(gs, "pavio").is_empty(), "antes do casaco, o pavio é só um pavio")
	Logic.interact(gs, "casaco")
	check(gs.has_item("bilhete_tomas"), "bilhete do pai no casaco")
	var fuse: Dictionary = Logic.interact(gs, "pavio")
	check(fuse.get("action", {}).get("id") == "c5_pavio", "o pavio de 1899")
	Logic.zoom_action(gs, "c5_pavio")
	check(gs.has_flag("lembranca") and not Logic.chapter_complete(gs), "a lembrança; dentro da foto o capítulo ainda não fecha")
	Logic.leave_photo(gs)
	check(Logic.chapter_complete(gs) and Logic.stage(gs) == "fim", "capítulo 5 completo")
	gs.free()


func test_epilogo_walkthrough() -> void:
	var gs = fresh()
	Logic.start_chapter(gs, 6)
	check(gs.chapter == 6 and gs.view == "cocheira" and gs.plates == 3, "epílogo começa na cocheira com 3 chapas")
	check(gs.has_item("relatorio") and gs.has_flag("lembranca"), "relatório em branco; o capítulo 5 conta como feito")
	check(Logic.stage(gs) == "e_caixa", "primeira etapa: a caixa de lata")
	Logic.go_view(gs, "prev")
	check(gs.view == "cocheira", "portão trancado: a seta não chega ao poço")

	# A caixa e o chapéu.
	check(Logic.interact(gs, "caixa").get("open") == "lock", "caixa de lata com cadeado")
	check(not Logic.try_code(gs, "caixa", "317"), "3h17 não abre a caixa")
	check(Logic.try_code(gs, "caixa", "300") and gs.has_item("vale"), "3h00 abre a caixa: o vale")
	Logic.select_item(gs, "vale")
	Logic.interact(gs, "carruagem")
	check(not gs.has_flag("cocheiro_falou") and gs.has_item("vale"), "sem saber quem é, o cocheiro nega")
	check(Logic.take_photo(gs), "fotografa a cocheira")
	Logic.develop(gs, "cocheira")
	Logic.enter_photo(gs, "cocheira")
	var hats: Dictionary = Logic.interact(gs, "chapeus")
	check(hats.get("open") == "choice" and hats.get("cells").size() == 4, "quatro chapéus de 1899")
	check(Logic.choose(gs, "chapeus", "Bastião").is_empty(), "Bastião: chapéu sem pena")
	check(Logic.choose(gs, "chapeus", "D. Ramos").is_empty() and not gs.has_flag("chapeu_certo"), "sem ver o chapéu do prego, nenhum dono é certo")
	Logic.leave_photo(gs)
	Logic.interact(gs, "chapeu_prego")
	check(gs.has_flag("viu_chapeu_prego"), "o chapéu do prego, visto em 1924")
	Logic.enter_photo(gs, "cocheira")
	check(Logic.choose(gs, "chapeus", "D. Ramos").get("close") == true and gs.has_flag("chapeu_certo"), "D. Ramos, apontador")
	Logic.leave_photo(gs)
	Logic.select_item(gs, "vale")
	Logic.interact(gs, "carruagem")
	check(gs.has_flag("cocheiro_falou") and gs.has_item("manivela") and not gs.has_item("vale"), "Damião confessa e dá a manivela")

	# O quarto.
	gs.view = "quarto"
	check(Logic.interact(gs, "relogio_quarto").is_empty(), "antes do vidro, o relógio é só um relógio parado")
	check(Logic.interact(gs, "frasco").get("open") == "zoom" and gs.has_flag("leu_gotas"), "vidro de dedaleira: 10 gotas às 2h40")
	var clock: Dictionary = Logic.interact(gs, "relogio_quarto")
	check(clock.get("open") == "clock_set" and clock.get("id") == "quarto", "relógio do quarto")
	check(clock.get("minute_step") == 1, "o relógio do quarto anda de minuto em minuto (3h17)")
	check(not Logic.set_clock(gs, 2, 40, "quarto"), "2h40 é a hora do atestado")
	check(Logic.set_clock(gs, 3, 17, "quarto") and gs.has_item("chave_portao"), "3h17: bilhete de Ester e a chave")
	Logic.select_item(gs, "relatorio")
	check(Logic.interact(gs, "escrivaninha_quarto").is_empty(), "sem o livro de ouro, o relatório espera")

	# O poço.
	gs.view = "cocheira"
	Logic.select_item(gs, "chave_portao")
	Logic.interact(gs, "portao")
	check(gs.has_flag("portao_aberto") and not gs.has_item("chave_portao"), "portão aberto")
	Logic.go_view(gs, "prev")
	check(gs.view == "poco", "a seta chega ao poço")
	Logic.select_item(gs, "manivela")
	check(Logic.interact(gs, "sarilho").get("open") == "sequence", "manivela no sarilho")
	check(not Logic.try_sequence(gs, "sarilho", ["trava", "sino_1", "sino_3", "manivela", "freio"]) and gs.has_item("manivela"), "fora da ordem, a corda trava")
	check(Logic.take_photo(gs), "fotografa o poço")
	Logic.develop(gs, "poco")
	Logic.enter_photo(gs, "poco")
	check(Logic.interact(gs, "placa_sarilho").get("overlay") == "paper" and gs.has_flag("leu_sinais"), "placa dos sinais")
	Logic.leave_photo(gs)
	check(Logic.try_sequence(gs, "sarilho", ["sino_1", "trava", "sino_3", "manivela", "freio"]) and gs.has_flag("gaiola_desceu"), "a gaiola desce")
	Logic.interact(gs, "gaiola_poco")
	check(not gs.has_flag("passaro_solto"), "antes do relatório, Lúcia não abre a gaiola")

	# O livro de ouro e o relatório.
	gs.view = "quarto"
	check(Logic.take_photo(gs), "fotografa o quarto")
	Logic.develop(gs, "quarto")
	Logic.enter_photo(gs, "quarto")
	check(Logic.interact(gs, "livro_ouro").get("overlay") == "paper" and gs.has_flag("leu_livro_ouro"), "livro de ouro: a pepita do apontador")
	Logic.leave_photo(gs)
	Logic.select_item(gs, "relatorio")
	var q1: Dictionary = Logic.interact(gs, "escrivaninha_quarto")
	check(q1.get("open") == "choice" and q1.get("id") == "relatorio_1", "relatório: primeira pergunta")
	check(Logic.choose(gs, "relatorio_1", "Augusto Monteverde").is_empty(), "nome errado não entra no relatório")
	check(Logic.choose(gs, "relatorio_1", "Joaquim Monteverde").get("id") == "relatorio_2", "Joaquim mandou")
	check(Logic.choose(gs, "relatorio_2", "Damião Ramos").get("id") == "relatorio_3", "Damião acendeu")
	check(Logic.choose(gs, "relatorio_3", "Augusto Monteverde").get("close") == true and gs.has_item("relatorio_pronto"), "Augusto encobriu")
	check(not Logic.chapter_complete(gs), "relatório pronto, mas a gaiola ainda está fechada")

	# O pássaro.
	gs.view = "poco"
	Logic.interact(gs, "gaiola_poco")
	check(gs.has_flag("passaro_solto") and Logic.chapter_complete(gs) and Logic.stage(gs) == "fim", "epílogo completo")
	gs.free()


func test_chapter5_rules() -> void:
	var gs = fresh()
	Logic.start_chapter(gs, 5)
	var n := 0
	for i in range(1, 41):
		if not Logic.Cap5.ESCALA.has(i) and not Logic.Cap5.HANGING_1924.has(i):
			n += 1
			check(i == Logic.Cap5.FATHER_TAG, "o único gancho vazio fora da escala é o 14")
	check(n == 1, "só um gancho vazio fora da escala")
	check(Logic.Cap5.ESCALA.size() + 1 == 31, "30 na escala + o pai = 31")
	# 8,5 m a 2 minutos por metro: 17 minutos antes das 3h17.
	check(Logic.Cap5.LAST_FIRE == [3, 0], "o último fogo às 3h00")
	# Quadro antes da escala: o 14 ainda não diz nada.
	check(Logic.choose(gs, "quadro", "14").is_empty() and not gs.has_flag("pai_entrou"), "sem a escala, o 14 é só mais um gancho vazio")
	gs.free()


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
		"c3_tesoura", "c3_molde", "c3_bolso", "c3_dechado", "c3_carreteis", "c3_bau", "c3_manto", "c3_menina",
		"c4_porta", "c4_tabela", "c4_cordas", "c4_dobre", "c4_mineiro", "c4_exvoto", "c4_batismo", "c4_voz", "c4_exame",
		"c4_tombo", "c4_portinhola", "c4_grade", "c4_cruz", "c2_frascos", "c2_tinta",
		"c5_pe_de_cabra", "c5_tabuas", "c5_grade", "c5_carbureto", "c5_lamparina", "c5_chapa", "c5_auditoria", "c5_pavio",
		"c5_clausula", "c5_boca", "c5_chapas", "c5_casaco", "c5_lembranca",
		"e_caixa", "e_chapeu", "e_cocheiro", "e_gotas", "e_relogio", "e_portao", "e_sinais", "e_gaiola", "e_livro", "e_relatorio", "e_passaro", "fim"]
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
	# 0.8.1: todo nome escondido sem nada na arte ganha uma marca, dentro da própria área de toque.
	var painted := ["nome_laboratorio", "nome_vela"]
	var kinds := ["risco", "giz", "lapis", "bordado", "ferro"]
	var hidden := {}
	for view in Hotspots.HOTSPOTS:
		for h in Hotspots.HOTSPOTS[view]:
			if h["shape"] == "hidden" and Content.NAME_SPOTS.has(h["id"]):
				hidden[h["id"]] = h["rect"]
	for spot in hidden:
		check(Hotspots.NAME_MARKS.has(spot) or painted.has(spot), "nome escondido %s tem marca" % spot)
	for spot in Hotspots.NAME_MARKS:
		var m: Dictionary = Hotspots.NAME_MARKS[spot]
		check(hidden.has(spot), "marca %s fica num nome escondido" % spot)
		check(kinds.has(m["kind"]), "marca %s de tipo conhecido" % spot)
		if hidden.has(spot):
			check(hidden[spot].has_point(m["at"]), "marca %s dentro da área de toque" % spot)


## Vídeo de encerramento: está no pacote, só toca em português e a web não o leva.
func test_closing_video() -> void:
	var ClosingVideo = load("res://scripts/ui/panels/closing_video.gd")
	check(ResourceLoader.exists(ClosingVideo.VIDEO), "vídeo de encerramento no projeto")
	var before := TranslationServer.get_locale()
	TranslationServer.set_locale("pt_BR")
	check(ClosingVideo.available(), "vídeo toca em português")
	TranslationServer.set_locale("en")
	check(not ClosingVideo.available(), "vídeo não toca em inglês (narração em português)")
	TranslationServer.set_locale(before)
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	var web := presets.substr(0, presets.find("[preset.1]"))
	check(web.contains("assets/video/*"), "a web não leva o vídeo")


## Remendos (0.7.5): cada um tem marca, posição gravada e imagem.
func test_art_patches() -> void:
	var PatchPos = load("res://scripts/ui/remendos_pos.gd")
	for p in Hotspots.ART_PATCHES:
		check((p.has("flag") or p.has("unless")) and p.has("patch") and Content.VIEWS.has(p["view"]), "remendo %s bem formado" % p["patch"])
		var png := "res://assets/art/remendos/%s.png" % p["patch"]
		check(ResourceLoader.exists(png) == PatchPos.POS.has(p["patch"]), "remendo %s: imagem e posição andam juntas" % p["patch"])
	for n in ["nave_1924_sem_boneca", "nave_1924_sem_folheto", "nave_1924_sem_apagador", "nave_1924_campanario_aberto",
			"nave_1924_cabeca", "nave_1924_braco", "nave_1924_perna", "nave_1924_peito_aberto",
			"coro_1924_cabeca_caida", "coro_1924_tombo_aberto",
			"cocheira_1924_caixa_aberta", "cocheira_1924_portao_aberto", "poco_1924_gaiola_aberta"]:
		check(PatchPos.POS.has(n), "remendo %s gerado" % n)
	var order: Array = Hotspots.ART_PATCHES.map(func(p): return p["patch"])
	check(order.find("espelho_1924_sem_recado") > order.find("espelho_1924_aparador_aberto"),
			"recado pego não volta com o aparador aberto (o remendo sem recado vem por cima)")
	var gs = fresh()
	var ids := func(): return Content.hotspots_for("espelho", 1924, gs).map(func(h): return h["id"])
	check(ids.call().has("bilhete_ester"), "recado tocável com a porta fechada")
	gs.set_flag("porta_aberta")
	check(ids.call().has("bilhete_ester"), "recado continua com a porta aberta (o remendo da porta não o apaga)")
	var tau := func(): return Content.hotspots_for("nave", 1924, gs).map(func(h): return h["id"]).has("cruz_tau")
	check(tau.call(), "cruz em T tocável com a porta fechada")
	gs.set_flag("campanario_aberto")
	check(not tau.call(), "cruz em T some com a porta do campanário aberta")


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
	# Tela "Mais jogos": texto e situação traduzidos; todo jogo tem ícone.
	for game in Content.OTHER_GAMES:
		texts.append(game["text"])
		texts.append(game["status"])
		check(ResourceLoader.exists("res://assets/art/jogos/%s.png" % game["id"]), "ícone de %s em Mais jogos" % game["name"])
	# Iguais ao português por natureza (nome de planta, nome próprio).
	var same_ok := ["Mulungu", "Altar"]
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
		# A grade do Cap. 4: as palavras marcadas na tradução da página formam a frase traduzida.
		var grade = Cardan.new(TranslationServer.translate(Cap4.TOMBO_PAGE))
		var seen := "".join(grade.visible_words(0))
		var wanted := TranslationServer.translate(Cap4.GRADE_MESSAGE)
		for mark in [" ", ".", "。", "、", "，", ",", ";"]:
			seen = seen.replace(mark, "")
			wanted = wanted.replace(mark, "")
		check(seen.to_upper() == wanted.to_upper(), "%s: a grade mostra a frase traduzida" % code)
	TranslationServer.set_locale("pt_BR")
	check(Content.item_name("camera") == "Câmera", "português volta ao original")
	check(Art.load_art("coroa_zoom").resource_path.ends_with("coroa_zoom.jpg"), "coroa em português")


## Loja falsa com os mesmos sinais e métodos do plugin GodotGooglePlayBilling.
class FakeBilling extends RefCounted:
	signal connected
	signal disconnected
	signal connect_error(code: int, message: String)
	signal query_product_details_response(response: Dictionary)
	signal query_purchases_response(response: Dictionary)
	signal on_purchase_updated(response: Dictionary)
	signal acknowledge_purchase_response(response: Dictionary)
	var ready := false
	var calls: Array = []
	var acknowledged: Array = []

	func initPlugin() -> void:
		calls.append("init")

	func startConnection() -> void:
		calls.append("connect")

	func isReady() -> bool:
		return ready

	func queryProductDetails(_ids: PackedStringArray, _type: String) -> void:
		calls.append("details")

	func queryPurchases(_type: String, _subs: bool) -> void:
		calls.append("purchases")

	func purchase(_id: String, _option: String, _offer: String, _personalized: bool) -> Dictionary:
		calls.append("purchase")
		return {"response_code": 0, "debug_message": ""}

	func acknowledgePurchase(token: String) -> void:
		acknowledged.append(token)


func _purchase(state: int, token: String, acknowledged: bool) -> Dictionary:
	return {"product_ids": PackedStringArray([StoreScript.PRODUCT_ID]), "purchase_state": state,
		"purchase_token": token, "is_acknowledged": acknowledged}


func _details() -> Dictionary:
	return {"response_code": 0, "product_details": [{"product_id": StoreScript.PRODUCT_ID,
		"one_time_purchase_offer_details_list": [{"formatted_price": "R$ 19,99"}]}]}


func _new_store():
	var store = StoreScript.new()
	store.save_enabled = false
	store.mode = StoreScript.Mode.PLAY
	return store


func test_store() -> void:
	# Quem pode jogar o quê.
	var store = _new_store()
	check(store.chapter_allowed(0) and store.chapter_allowed(1), "prólogo e Capítulo 1 grátis")
	check(not store.chapter_allowed(2) and not store.chapter_allowed(6), "Capítulo 2 e epílogo travados sem a compra")
	store.mode = StoreScript.Mode.FULL
	check(store.chapter_allowed(6), "no PC o jogo vem completo")
	store.mode = StoreScript.Mode.DEMO
	check(not store.chapter_allowed(2) and not store.can_buy(), "na web é só a demonstração, sem compra")
	store.free()

	# Conexão, preço da loja, cancelamento, pagamento pendente e compra concluída.
	store = _new_store()
	var fake := FakeBilling.new()
	store.use_backend(fake)
	check(fake.calls == ["init", "connect"] and store.status == "connecting", "liga o plugin e conecta")
	fake.ready = true
	fake.connected.emit()
	check(fake.calls.has("details") and fake.calls.has("purchases"), "ao conectar, pede o preço e as compras")
	fake.query_purchases_response.emit({"response_code": 0, "purchases": []})
	check(not store.owned, "sem compra, continua travado")
	fake.query_product_details_response.emit(_details())
	check(store.price_text == "R$ 19,99" and store.status == "ready", "preço vem da Google Play")
	store.buy()
	check(fake.calls.has("purchase") and store.status == "buying", "comprar abre a Google Play")
	fake.on_purchase_updated.emit({"response_code": StoreScript.RESPONSE_USER_CANCELED, "debug_message": ""})
	check(store.status == "canceled" and not store.owned, "compra cancelada não libera")
	store.buy()
	fake.on_purchase_updated.emit({"response_code": 0, "purchases": [_purchase(StoreScript.STATE_PENDING, "t1", false)]})
	check(store.status == "pending" and not store.owned, "pagamento pendente não libera")
	check(fake.acknowledged.is_empty(), "pendente não é confirmado")
	fake.on_purchase_updated.emit({"response_code": 0, "purchases": [_purchase(StoreScript.STATE_PURCHASED, "t1", false)]})
	check(store.owned and store.status == "done", "pagamento confirmado libera o jogo")
	check(fake.acknowledged == ["t1"], "compra é confirmada (acknowledge)")
	check(store.chapter_allowed(2) and store.chapter_allowed(6), "com a compra, todos os capítulos")
	# Reembolso: a loja responde sem a compra.
	fake.query_purchases_response.emit({"response_code": 0, "purchases": []})
	check(not store.owned, "reembolso tira o desbloqueio")
	# Sem resposta da loja (erro), mantém o que estava guardado.
	store.owned = true
	fake.query_purchases_response.emit({"response_code": 12, "purchases": []})
	check(store.owned, "erro de rede não tira a compra")
	store.free()

	# Restaurar compra feita em outro aparelho.
	store = _new_store()
	fake = FakeBilling.new()
	store.use_backend(fake)
	fake.ready = true
	store.restore()
	check(store.status == "restoring" and fake.calls.count("purchases") == 1, "restaurar consulta as compras")
	fake.query_purchases_response.emit({"response_code": 0, "purchases": []})
	check(store.status == "nothing" and not store.owned, "nada para restaurar")
	store.restore()
	fake.query_purchases_response.emit({"response_code": 0, "purchases": [_purchase(StoreScript.STATE_PURCHASED, "t2", true)]})
	check(store.owned and store.status == "done", "restaurar libera o jogo")
	check(fake.acknowledged.is_empty(), "compra já confirmada não é confirmada de novo")
	store.free()

	# Comprar antes da loja responder: compra assim que o produto chegar.
	store = _new_store()
	fake = FakeBilling.new()
	store.use_backend(fake)
	store.buy()
	check(fake.calls.count("connect") == 2 and not fake.calls.has("purchase"), "sem conexão, reconecta antes")
	fake.ready = true
	fake.connected.emit()
	fake.query_product_details_response.emit(_details())
	check(fake.calls.has("purchase"), "compra sai quando o produto chega")
	fake.on_purchase_updated.emit({"response_code": StoreScript.RESPONSE_ITEM_ALREADY_OWNED})
	check(fake.calls.count("purchases") == 2, "já comprado: busca a compra")
	store.free()

	# Produto não ativo no Play Console, ou app fora da Google Play; e sem internet.
	store = _new_store()
	fake = FakeBilling.new()
	store.use_backend(fake)
	fake.ready = true
	fake.connected.emit()
	fake.query_product_details_response.emit({"response_code": 0, "product_details": []})
	check(store.status == "unavailable", "produto ausente: compra indisponível")
	fake.connect_error.emit(2, "sem rede")
	check(store.status == "offline", "sem conexão avisa")
	store.free()


func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failures += 1
		printerr("FALHOU: " + label)
