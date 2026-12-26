extends RefCounted
## Menus: principal, pausa, configurações, capítulos, créditos e fim de capítulo.

const Content := preload("res://scripts/game/content.gd")
const Logic := preload("res://scripts/game/logic.gd")
const TitleScreen := preload("res://scripts/ui/panels/title_screen.gd")
const MenuPanel := preload("res://scripts/ui/panels/menu_panel.gd")
const SettingsPanel := preload("res://scripts/ui/panels/settings_panel.gd")
const ListPanel := preload("res://scripts/ui/panels/list_panel.gd")
const StoryPanel := preload("res://scripts/ui/panels/story_panel.gd")
const IntroPanel := preload("res://scripts/ui/panels/intro_panel.gd")
const ClosingVideo := preload("res://scripts/ui/panels/closing_video.gd")
const UnlockPanel := preload("res://scripts/ui/panels/unlock_panel.gd")
const GamesPanel := preload("res://scripts/ui/panels/games_panel.gd")

var main
## O que fazer quando o jogador fecha a tela de desbloqueio sem comprar (botão ou voltar).
var _unlock_back := Callable()


func _init(owner) -> void:
	main = owner


func show_title() -> void:
	main.close_modal()
	main.modal_kind = "title"
	var screen := TitleScreen.new()
	var where := ""
	if GameState.has_save():
		var data_chapter := _saved_chapter()
		where = Content.chapter_title(data_chapter).split(" — ")[0]
	screen.setup(GameState.has_save(), where)
	screen.chosen.connect(_on_title_choice)
	main.modal_layer.add_child(screen)
	Audio.bed("music_menu")


func _saved_chapter() -> int:
	# Lê só o capítulo do arquivo, sem carregar a partida.
	var data = JSON.parse_string(FileAccess.get_file_as_string(GameState.save_path))
	if typeof(data) == TYPE_DICTIONARY:
		return int(data.get("chapter", 0))
	return 0


func _on_title_choice(id: String) -> void:
	GameState.play("click")
	match id:
		"continue":
			continue_game()
		"new":
			_confirm_overwrite(0, true)
		"chapters":
			show_chapters(true)
		"settings":
			show_settings(true)
		"credits":
			show_credits()
		"games":
			show_games()
		"quit":
			main.get_tree().quit()


## Começar um capítulo apaga a partida salva; pergunta antes se há algo a perder.
func _confirm_overwrite(chapter: int, from_title: bool) -> void:
	if not GameState.has_save():
		start_chapter_fresh(chapter)
		return
	var panel := MenuPanel.new()
	var where := Content.chapter_title(_saved_chapter()).split(" — ")[0]
	panel.setup("Começar de novo?", [["Sim, apagar o jogo salvo", "yes"], ["Voltar", "no"]],
		tr("O jogo salvo (%s) será substituído.") % where)
	panel.chosen.connect(func(choice: String):
		GameState.play("click")
		if choice == "yes":
			start_chapter_fresh(chapter)
		elif from_title:
			show_title()
		else:
			show_pause())
	main.open_modal(panel, "confirm", from_title)


func show_intro() -> void:
	main.close_modal()
	main.modal_kind = "intro"
	var intro := IntroPanel.new()
	intro.finished.connect(func(): start_chapter_fresh(0))
	main.modal_layer.add_child(intro)
	Audio.bed("music_menu")


func show_pause() -> void:
	var panel := MenuPanel.new()
	panel.setup("Pausa", [["Continuar", "resume"], ["Caderno", "notebook"], ["Configurações", "settings"], ["Menu principal", "title"]])
	panel.chosen.connect(_on_pause_choice)
	main.open_modal(panel, "pause")


func _on_pause_choice(id: String) -> void:
	GameState.play("click")
	match id:
		"resume":
			main.close_modal()
		"notebook":
			main.open_notebook()
		"settings":
			show_settings(false)
		"title":
			show_title()


func show_settings(from_title: bool) -> void:
	var panel := SettingsPanel.new()
	panel.closed.connect(func():
		if from_title:
			show_title()
		else:
			show_pause())
	panel.erase_requested.connect(func():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.save_path))
		Settings.set_value("unlocked_chapter", 0)
		GameState.reset()
		show_title())
	main.open_modal(panel, "settings", from_title)


func show_chapters(from_title: bool) -> void:
	var rows: Array = []
	for chapter in Content.CHAPTERS:
		var playable: bool = chapter <= Content.LAST_PLAYABLE_CHAPTER
		var unlocked: bool = chapter <= Settings.unlocked_chapter
		var paid: bool = Store.chapter_allowed(chapter)
		var label := "Jogar" if playable and unlocked else ("Em breve" if not playable else "Bloqueado")
		var kind := "play"
		var text := Content.chapter_title(chapter)
		if playable and not unlocked:
			text += tr(" · termine o capítulo anterior")
		elif playable and not paid:
			label = "Desbloquear"
			kind = "unlock"
			text += tr(" · jogo completo")
		rows.append({"text": text, "action": label, "id": str(chapter), "kind": kind, "disabled": not (playable and unlocked)})
	var panel := ListPanel.new()
	panel.setup("Capítulos", rows)
	panel.closed.connect(func():
		if from_title:
			show_title()
		else:
			main.close_modal())
	panel.action.connect(func(id, kind):
		if kind == "unlock":
			show_unlock("Continuar", func(): _confirm_overwrite(int(id), from_title), func(): show_chapters(from_title), from_title)
		else:
			_confirm_overwrite(int(id), from_title))
	main.open_modal(panel, "chapters", from_title)


## Tela de desbloqueio. after: o que fazer depois da compra; back: ao fechar sem comprar.
func show_unlock(go_on_text: String, after: Callable, back: Callable, opaque: bool = false) -> void:
	var panel := UnlockPanel.new()
	panel.setup(go_on_text)
	_unlock_back = back
	panel.closed.connect(func():
		GameState.play("click")
		close_unlock())
	panel.unlocked.connect(func():
		GameState.play("click")
		_unlock_back = Callable()
		after.call())
	main.open_modal(panel, "unlock", opaque)


func close_unlock() -> void:
	var back := _unlock_back
	_unlock_back = Callable()
	if back.is_valid():
		back.call()
	else:
		show_title()


func show_credits() -> void:
	var rows: Array = []
	for line in Content.CREDITS:
		rows.append({"text": line})
	var panel := ListPanel.new()
	panel.setup("Créditos", rows)
	panel.closed.connect(show_title)
	main.open_modal(panel, "credits", true)


func show_games() -> void:
	var panel := GamesPanel.new()
	panel.closed.connect(func():
		GameState.play("click")
		show_title())
	main.open_modal(panel, "games", true)


func continue_game() -> void:
	if GameState.has_save() and not Store.chapter_allowed(_saved_chapter()):
		# Jogo salvo depois do Capítulo 1 (de antes da compra existir, ou após um reembolso):
		# fica guardado, mas só continua com o jogo completo.
		show_unlock("Continuar", continue_game, show_title, true)
		return
	main.close_modal()
	if not GameState.load_game():
		start_chapter_fresh(0)
		return
	GameState.say(tr("De volta a %s.") % Content.view_title(GameState.view).to_lower())
	main.check_chapter_end()


func start_chapter_fresh(chapter: int) -> void:
	# O jogo novo abre com a abertura; quem escolhe um capítulo já conhece a premissa.
	if chapter == 0 and main.modal_kind != "intro":
		show_intro()
		return
	main.close_modal()
	main.item_queue.clear()
	GameState.reset()
	if chapter == 0:
		GameState.commit()
		GameState.say("Uma estação vazia. Minha mala. Lá fora, um pássaro insiste: bem-te-vi.")
	else:
		Logic.start_chapter(GameState, chapter)


## Fim do epílogo: o vídeo de encerramento vem antes do painel "Fim" (só com o vídeo no pacote).
func show_chapter_end(after_video: bool = false) -> void:
	if GameState.chapter >= 6 and not after_video and ClosingVideo.available():
		_play_closing_video()
		return
	var names := GameState.names_found.size()
	var panel := StoryPanel.new()
	if GameState.chapter == 0:
		Settings.unlock(1)
		panel.setup([
			"Um apito corta a noite. Uma carruagem para diante da estação.",
			"O cocheiro tira o chapéu, sem surpresa nenhuma:",
			"— Dona Lúcia. Faz vinte e cinco anos que esperamos a senhora.",
			"No alto do relógio parado, o bem-te-vi canta uma vez.",
		], "Fim do prólogo", tr("Nomes dos mineiros encontrados: %d de 31.") % names,
			[["Menu", "title"], ["Seguir para o casarão", "next"]], "carruagem")
		GameState.play("whistle")
	elif GameState.chapter == 1:
		Settings.unlock(2)
		panel.setup([
			"O fecho cede. A tampa range.",
			"Dentro, o coronel de terno preto. Da boca entreaberta escorre terra escura — terra da mina.",
			"No meio dela, brilha uma pepita de ouro.",
			"Atrás de mim, a voz de Dona Ester:",
			"— Agora a senhora sabe por que todos os relógios param às 3h17.",
			"Quando me viro, ela já não está. A porta do corredor ficou aberta. Lá dentro, cheiro de álcool e ervas.",
		], "Fim do Capítulo 1", tr("Nomes dos mineiros encontrados: %d de 31.") % names,
			[["Menu", "title"], ["Seguir para a botica", "next"]], "fim_velorio")
	elif GameState.chapter == 2:
		Settings.unlock(3)
		panel.setup([
			"O vapor sobe do almofariz. Eu conheço este cheiro.",
			"Uma xícara pequena. Uma mão de homem. Uma voz calma, perto demais:",
			"— Beba, menina. Amanhã você não vai lembrar de nada.",
			"Na gaveta, trinta e um atestados. Todos de 14 de agosto. Todos \"febre\". Todos assinados por Augusto.",
			"Embaixo da ordem do coronel, a letra de Augusto: \"Esquecer basta.\"",
			"No corredor, alguém pedala uma máquina de costura no escuro.",
		], "Fim do Capítulo 2", tr("Nomes dos mineiros encontrados: %d de 31.") % names,
			[["Menu", "title"], ["Seguir para o quarto de costura", "next"]], "fim_botica")
	elif GameState.chapter == 3:
		Settings.unlock(4)
		panel.setup([
			"Debaixo da mesa, a menina aperta as duas mãos contra a boca. Em cima, a máquina começa a correr — alto, mais alto, para cobrir o choro.",
			"Passos no corredor. A voz de Augusto: — Onde está a filha do Vaz?",
			"Celeste não responde. Celeste nunca mais respondeu.",
			"De madrugada, uma mão me tira debaixo da mesa e me põe num trem. Na plataforma, um bem-te-vi canta.",
			"O vestidinho do baú é do meu tamanho de então. Na gola, em linha amarela: L. V.",
			"A menina sou eu.",
		], "Fim do Capítulo 3", tr("Nomes dos mineiros encontrados: %d de 31.") % names,
			[["Menu", "title"], ["Seguir para a capela", "next"]], "fim_costura")
	elif GameState.chapter == 4:
		Settings.unlock(5)
		panel.setup([
			"A cruz de duas travessas range e gira. A carta pesa mais do que o papel.",
			"\"Bento, abrir só depois da minha morte.\" A dinamite foi ordem dele. Ele sabia que os homens estavam lá dentro.",
			"No pé da página, a letra do padre: \"Que alguém de fora veja.\"",
			"Eu sou de fora. E sou daqui: afilhada dos dois que guardaram o segredo.",
			"Do nicho vem um vento frio, com cheiro de terra molhada. A mina passa por baixo desta casa.",
			"Lá no alto, o sino grande ainda vibra pelos 31.",
		], "Fim do Capítulo 4", tr("Nomes dos mineiros encontrados: %d de 31.") % names,
			[["Menu", "title"], ["Seguir para a mina", "next"]], "fim_capela")
	elif GameState.chapter == 5:
		Settings.unlock(6)
		panel.setup([
			"Atrás do vagonete, uma menina de sete anos aperta uma boneca de madeira.",
			"Um homem de chapéu, de costas, risca o fósforo. Ao lado dele, o coronel olha o relógio: três horas.",
			"Meu pai passa correndo, sem casaco, para dentro da galeria, gritando os nomes.",
			"No arco da mina, um bem-te-vi canta. O coronel se vira para o vagonete. Ele me viu.",
			"Às 3h17, a terra fecha a boca da galeria nova.",
			"O atestado em branco da botica tinha o meu tamanho.",
			"Eu vi. O bem-te-vi viu. E agora eu lembro.",
		], "Fim do Capítulo 5", tr("Nomes dos mineiros encontrados: %d de 31.") % names,
			[["Menu", "title"], ["Seguir para o casarão", "next"]], "fim_mina")
	else:
		var lines := [
			"O bem-te-vi canta no alto da torre. Atrás de mim, Celeste, de luto, com um carretel de linha amarela na mão.",
			"— Lu. — A voz dela falha, como uma porta que ninguém abre há vinte e cinco anos.",
			"Eu não sabia que lembrava do cheiro dela. Lembro.",
			"O relatório vai para o Rio no trem das 5h10. A Companhia vai cobrar o que pagou, e a família de cada um dos 31 vai saber a causa certa.",
			"No casarão, um por um, os relógios voltam a andar.",
			"O pássaro viu tudo. Agora, todo mundo vai ver.",
		]
		if names >= Content.MINERS.size():
			lines.append("Celeste me entrega o manto dos nomes, dobrado. Os 31 estão comigo: eu achei cada um.")
		panel.setup(lines, "Fim", tr("Nomes dos mineiros encontrados: %d de 31.") % names,
			[["Menu", "title"], ["Créditos", "credits"]], "fim_epilogo")
	panel.chosen.connect(_on_chapter_end_choice)
	main.open_modal(panel, "chapter_end")
	Audio.bed("music_menu")


func _play_closing_video() -> void:
	main.close_modal()
	main.modal_kind = "video"
	Audio.bed("")
	var video := ClosingVideo.new()
	video.finished.connect(func(): show_chapter_end(true))
	main.modal_layer.add_child(video)


func _on_chapter_end_choice(id: String) -> void:
	GameState.play("click")
	match id:
		"title":
			show_title()
		"next":
			var next_chapter := GameState.chapter + 1
			if not Store.chapter_allowed(next_chapter):
				show_unlock("Seguir para a botica", _start_next_chapter, show_chapter_end)
				return
			_start_next_chapter()
		"replay":
			start_chapter_fresh(GameState.chapter)
		"credits":
			show_credits()


func _start_next_chapter() -> void:
	main.close_modal()
	Logic.start_chapter(GameState, GameState.chapter + 1)
