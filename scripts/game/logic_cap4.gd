extends RefCounted
## Regras do Capítulo 4 — A Capela. 13 etapas, 9 puzzles de dedução, 3 ramos.
## Porta do campanário (folheto + apagador) destrava o campanário.
## Ramo A, o pai: tabela de sinais (1899) · cordas cruzadas · dobre pelos 31 → cabeça →
##   mineiro de madeira (partes comparadas com 1899) → chave da cruz.
## Ramo C, a madrinha: ex-voto que não estava lá em 1899 → boneca ("nascida no dia da
##   santa") + festa de 4/12 na tabela + 7 anos no bilhete → Livro de Batismos, dez. 1891.
## Ramo B, a confissão: a voz (1899) · exame de consciência (V, VII, VIII) → chave do fecho
##   → Livro de Tombo · chave da cruz → portinhola → grade · grade sobre a página →
##   "A ORDEM FOI DELE. ESTÁ ATRÁS DA CRUZ." · cruz de Lorena → a carta do coronel.
## Fim: carta + batismo + voz. Desenho completo em docs/cap4-capela.md.

const Names := preload("res://scripts/game/names.gd")
const I18n := preload("res://scripts/game/i18n.gd")

const BELLS := ["Grande", "Médio", "Pequeno"]
## Ponta da esquerda, do meio e da direita, seguidas pela viga até o sino.
const ROPE_CODE := "Grande-Pequeno-Médio"
## 31 mortos: o grande uma vez por dezena, o pequeno uma vez por unidade, o médio fecha.
const DOBRE := ["Grande", "Grande", "Grande", "Pequeno", "Médio"]

## Encaixes do mineiro de madeira: três braços e três pernas soltos ao pé da parede.
const MINER_PARTS := ["Braço erguendo a picareta", "Braço com um terço", "Mão aberta",
	"Perna com a botina remendada", "Pé descalço", "Bota com espora"]
const RIGHT_ARM := "Braço erguendo a picareta"
const RIGHT_LEG := "Perna com a botina remendada"

## Parede dos milagres em 1924. A boneca é a única que não estava lá em 1899.
const EX_VOTOS := ["Cabeça de cera", "Mão de cera", "Perna de cera", "Coração de lata",
	"Par de olhos de prata", "Menino de cera", "Casinha de madeira", "Boneca de madeira"]
const NEW_EX_VOTO := "Boneca de madeira"

## Livro de Batismos: um volume por ano, um caderno por mês.
const YEARS := [1885, 1886, 1887, 1888, 1889, 1890, 1891, 1892, 1893, 1894, 1895, 1896, 1897, 1898, 1899]
const MONTHS := ["Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho", "Julho", "Agosto",
	"Setembro", "Outubro", "Novembro", "Dezembro"]
## Nascida no dia de Santa Bárbara (4/12) e com 7 anos em 14/08/1899: dezembro de 1891.
const BAPTISM_YEAR := 1891
const BAPTISM_MONTH := "Dezembro"

const NUMERALS := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
const COMMANDMENTS := ["Amar a Deus sobre todas as coisas", "Não tomar seu santo nome em vão",
	"Guardar domingos e festas", "Honrar pai e mãe", "Não matar", "Não pecar contra a castidade",
	"Não furtar", "Não levantar falso testemunho", "Não desejar a mulher do próximo",
	"Não cobiçar as coisas alheias"]
## Matar, furtar, levantar falso testemunho: o que ele fez (IX e X são de desejo).
const EXAME := ["V", "VII", "VIII"]

## Página do Livro de Tombo. Entre colchetes, as palavras que a grade deixa ver com a
## cruz para cima. A tradução marca as próprias palavras: a cifra funciona em todo idioma.
const TOMBO_PAGE := "Aos quinze dias de agosto de 1899, nesta Capela de Santa Bárbara, encomendei a Deus as almas dos trinta e um homens da Mina da Aurora. Foi a febre, disse o médico. [A] [ordem] do Senhor é misteriosa. [Foi] [dele] a vontade, e não nossa. A família [está] de luto e o povo, em silêncio. Rezamos [atrás] das portas fechadas, diante [da] [cruz]. — Pe. Bento Monteverde"
const TOMBO_MARGIN := "Na margem, a lápis: \"O que ouvi pela grade, só pela grade se lê.\""
const GRADE_MESSAGE := "A ORDEM FOI DELE. ESTÁ ATRÁS DA CRUZ."
## Quatro cruzes na capela; só a do confessionário tem duas travessas, como a da grade.
const CROSSES := {"cruz_altar": "latina", "pia": "grega", "cruz_tau": "tau", "cruz_lorena": "lorena"}

## Áreas em branco das artes de zoom (coordenadas 1920x1080) onde o jogo escreve o texto,
## nos 6 idiomas. Células da parede de 1924: uma por ex-voto, na ordem de EX_VOTOS (na arte,
## a fileira de baixo é menino, olhos, casinha e boneca, igual à cena).
const TABELA_RECT := Rect2(590, 150, 730, 900)
## Linhas pintadas da pauta em tabela_zoom_1899 (y, medido na arte 153, 0.7.8): o texto se apoia nelas.
const TABELA_RULES := [202, 261, 315, 373, 432, 490, 548, 605, 662, 718, 774, 830, 885, 940, 995, 1049]
## O bilhete preso no nó está inclinado na arte: o texto gira junto (angle em _cordas).
const BILHETE_RECT := Rect2(1100, 300, 400, 520)
## Faixa clara na base da tábua (arte 152, 0.7.8, com a faixa alongada no corte): uma área só, com quebra de linha.
const TABUA_RECTS := [Rect2(712, 782, 476, 165)]
## Páginas do Livro de Tombo em tombo_zoom (a lombada é inclinada: as áreas ficam longe dela).
## O livro está visto de lado: o texto gira junto com as linhas pautadas de cada página.
const TOMBO_RECTS := [Rect2(400, 275, 430, 375), Rect2(1045, 215, 400, 320)]
const BATISMO_RECTS := [Rect2(350, 320, 580, 520), Rect2(1030, 330, 590, 470)]
## Inclinação da pauta de cada página na arte do batismo (medida nas linhas pautadas da arte 141, 0.7.5).
const BATISMO_ANGLES := [-5.0, -6.5]
const EX_VOTO_CELLS := [Rect2(270, 90, 280, 420), Rect2(690, 100, 230, 400), Rect2(1050, 100, 230, 520),
	Rect2(1420, 130, 260, 340), Rect2(680, 620, 250, 260), Rect2(300, 620, 220, 350), Rect2(1050, 620, 260, 300),
	Rect2(1430, 620, 240, 350)]

const SIGNALS_TABLE := ["Missa: o médio, três vezes.", "Ângelus: o pequeno, três vezes três.",
	"Festa de Santa Bárbara, 4 de dezembro: todos os sinos, ao meio-dia.",
	"Morte na mina: conte os mortos.", "Primeiro o grande, uma vez por dezena;", "depois o pequeno, uma vez por unidade.",
	"O médio fecha o dobre."]


static func on_start(gs) -> void:
	gs.add_note("A capela da família. Padre Bento, irmão do coronel, é o capelão.")
	gs.say("No fim do corredor, uma porta estreita dá para a capela da casa. Cheiro de cera fria. Alguém acabou de apagar as velas.")


static func interact(gs, id: String) -> Dictionary:
	var past: bool = gs.is_past()
	match id:
		"santa":
			gs.say("Santa Bárbara, com a torre na mão. As velas aos pés dela ainda estão acesas." if past
				else "Santa Bárbara, padroeira dos mineiros. Os olhos de vidro brilham no escuro, e parecem me seguir.")
		"bancos":
			return _bancos(gs, past)
		"castical_nave":
			return _castical(gs, past)
		"porta_campanario":
			return _porta(gs, past)
		"parede_milagres":
			return _parede(gs, past)
		"tabua_votiva":
			return _tabua(gs, past)
		"mineiro":
			return _mineiro(gs, past)
		"cruz_altar", "pia", "cruz_tau", "cruz_lorena":
			return _cruz(gs, id, past)
		"viga":
			return _viga(gs, past)
		"cordas":
			return _cordas(gs, past)
		"tabela":
			return _tabela(gs, past)
		"estante":
			return _estante(gs, past)
		"escada":
			gs.say("A escada da torre. No alto, o vulto dos sinos." if past
				else "A escada sobe para os sinos. Os degraus rangem; não vou arriscar.")
		"cortina":
			return _cortina(gs, past)
		"portinhola":
			return _portinhola(gs, past)
		"genuflexorio":
			return _genuflexorio(gs, past)
		"comoda_paramentos":
			return _comoda(gs, past)
	return {}


# --- Porta do campanário ----------------------------------------------------

static func _bancos(gs, past: bool) -> Dictionary:
	if past:
		gs.say("Os bancos estão vazios. Num deles, um terço esquecido.")
		return {}
	if gs.has_flag("folheto_pego"):
		gs.say("Bancos de madeira escura. Ninguém se senta aqui há muito tempo.")
		return {}
	gs.set_flag("folheto_pego")
	gs.play("pickup")
	gs.say("Num banco, um folheto dobrado: a missa de sétimo dia do coronel.")
	gs.add_item("folheto")
	gs.commit()
	return {}


static func _castical(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O castiçal grande, com as velas acesas. O apagador está pendurado ao lado.")
		return {}
	if gs.has_flag("apagador_pego"):
		gs.say("O castiçal, com as velas apagadas há pouco. O pavio ainda está morno.")
		return {}
	gs.set_flag("apagador_pego")
	gs.play("pickup")
	gs.say("Ao lado do castiçal, um apagador de velas de haste comprida e fina.")
	gs.add_item("apagador")
	gs.commit()
	return {}


static func _porta(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A porta do campanário, aberta. Alguém acabou de descer a escada.")
		return {}
	if gs.has_flag("campanario_aberto"):
		gs.say("A porta do campanário, aberta. A escada sobe no escuro.")
		return {}
	match gs.selected_item:
		"folheto":
			gs.set_flag("folheto_sob_porta")
			gs.selected_item = ""
			gs.remove_item("folheto")
			gs.play("page")
			gs.say("Passo o folheto aberto por baixo da porta. Fica só uma ponta do meu lado.")
			gs.commit()
			return {}
		"apagador":
			if not gs.has_flag("folheto_sob_porta"):
				# Sem o papel embaixo, a chave cairia fora de alcance: Lúcia não arrisca.
				gs.say("Se eu empurrar a chave agora, ela cai no chão do outro lado, longe da minha mão.")
				return {}
			gs.set_flag("chave_no_papel")
			gs.selected_item = ""
			gs.remove_item("apagador")
			gs.play("tick")
			gs.say("Enfio a haste do apagador na fechadura e empurro. Do outro lado, um tilintar abafado: a chave caiu no papel.")
			gs.commit()
			return {}
	if gs.has_flag("chave_no_papel"):
		gs.set_flag("campanario_aberto")
		gs.add_note("Abri o campanário: a chave estava na fechadura, do lado de dentro. Folheto por baixo da porta, apagador na fechadura.")
		gs.play("lock_open")
		gs.say("Puxo o folheto devagar. A chave vem junto, por baixo da porta. Abro o campanário.")
		gs.commit()
		return {}
	gs.play("lock_fail")
	if gs.has_flag("folheto_sob_porta"):
		gs.say("O folheto está embaixo da porta. Agora, algo fino para empurrar a chave.")
	else:
		gs.say("Trancada. Pelo buraco da fechadura vejo a chave, do lado de dentro. Há um vão entre a porta e o chão.")
	return {}


# --- Ramo A: os sinos e o pai ---------------------------------------------

static func _tabela(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("Uma tabela pregada na parede, comida pelo mofo. Só leio \"Sinais\" no alto.")
		return {}
	if not gs.has_flag("leu_tabela"):
		gs.set_flag("leu_tabela")
		gs.add_note("Tabela de sinais, 1899: festa de Santa Bárbara em 4 de dezembro. Morte na mina: primeiro o sino grande, uma vez por dezena de mortos; depois o pequeno, uma vez por unidade; o médio fecha o dobre.")
		gs.commit()
	return {"open": "zoom", "art": "tabela_zoom_1899", "overlay": "paper",
		"data": {"lines": ["Sinais da Capela de Santa Bárbara"] + SIGNALS_TABLE, "rects": [TABELA_RECT], "rules": TABELA_RULES, "wrap": true, "max_size": 64},
		"caption": "A tabela de sinais, nova, na letra do sacristão."}


static func _viga(gs, past: bool) -> Dictionary:
	if past:
		gs.say("As três cordas pendem retas, amarradas juntas por um nó apertado.")
		return {}
	if not gs.has_flag("viu_viga"):
		gs.set_flag("viu_viga")
		gs.commit()
	return {"open": "zoom", "art": "viga_zoom", "overlay": "ropes",
		"caption": "As três cordas sobem, se cruzam na viga e cada uma vai dar num sino. Os sinos têm tamanhos diferentes."}


static func _cordas(gs, past: bool) -> Dictionary:
	if past:
		if not gs.has_flag("leu_bilhete_cordas"):
			gs.set_flag("leu_bilhete_cordas")
			gs.add_note("Em 1899, as cordas dos sinos estavam amarradas com um bilhete: \"Por ordem do Coronel, nenhum sino hoje. — J. M.\" Ninguém dobrou pelos 31.")
			gs.commit()
		return {"open": "zoom", "art": "cordas_zoom_1899", "overlay": "paper",
			"data": {"lines": ["Por ordem do Coronel,", "nenhum sino hoje.", "— J. M."], "rects": [BILHETE_RECT], "wrap": true, "max_size": 64, "angle": -22.0},
			"caption": "As cordas, amarradas juntas. Preso no nó, um bilhete."}
	if gs.has_flag("dobre_ok"):
		gs.say("As cordas ainda balançam. O silêncio depois do dobre é maior que antes.")
		return {}
	if not gs.has_flag("cordas_ok"):
		return {"open": "lock", "id": "cordas", "digits": 3, "symbols": BELLS,
			"title": "Que sino cada corda toca? (esquerda, meio, direita)"}
	return {"open": "sequence", "id": "sinos", "title": "Os três sinos",
		"caption": "Puxe as cordas na ordem do dobre. Cada puxão já soa.",
		"buttons": [["Grande", "Grande", "sino_grande"], ["Médio", "Médio", "sino_medio"], ["Pequeno", "Pequeno", "sino_pequeno"]],
		"submit": "Dobrar os sinos", "max": 8}


static func try_ropes(gs, code: String) -> bool:
	if code != ROPE_CODE:
		gs.play("lock_fail")
		gs.say("Puxo de leve a corda da esquerda: não é o sino que eu esperava.")
		return false
	gs.set_flag("cordas_ok")
	gs.add_note("As cordas, da esquerda para a direita: sino grande, sino pequeno, sino médio.")
	gs.play("lock_open")
	gs.say("Esquerda, o grande. Meio, o pequeno. Direita, o médio. Agora sei qual corda é qual.")
	gs.commit()
	return true


static func try_dobre(gs, sequence: Array) -> bool:
	if sequence != DOBRE:
		gs.play("lock_fail")
		gs.say("Os sinos se calam. Não era esse o dobre.")
		return false
	gs.set_flag("dobre_ok")
	gs.add_note("Dobrei os sinos pelos 31: três no grande, um no pequeno, o médio fechando. Do sino grande caiu a cabeça de madeira de um mineiro.")
	gs.play("lock_open")
	gs.say("Pela primeira vez em 25 anos, São Lázaro ouve o dobre pelos 31. Lá do alto, enrolada num pano, cai uma cabeça de madeira.")
	gs.add_item("cabeca")
	gs.commit()
	return true


static func _tabua(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("Uma tábua votiva pintada, escura de fumaça de vela. Mal se vê um homem e uma menina.")
		return {}
	if not gs.has_flag("leu_tabua"):
		gs.set_flag("leu_tabua")
		gs.add_note("Tábua votiva de 1898: Santa Bárbara salvou Tomás Vaz do desmoronamento de 1897. Meu pai. Ele ofereceu um ex-voto do próprio corpo.")
		gs.commit()
	return {"open": "zoom", "art": "tabua_zoom_1899", "overlay": "paper",
		"data": {"lines": ["Milagre que fez Santa Bárbara", "a Tomás Vaz, perfurador, que saiu com vida", "do desmoronamento de 1897.",
			"Oferece o ex-voto do seu corpo.", "São Lázaro, 1898."], "rects": TABUA_RECTS, "wrap": true, "max_size": 56},
		"caption": "A tábua votiva, nova. Um mineiro de joelhos e, ao lado dele, uma menina pequena. Meu pai. A santa o devolveu uma vez."}


static func _mineiro(gs, past: bool) -> Dictionary:
	if past:
		if not gs.has_flag("viu_mineiro_1899"):
			gs.set_flag("viu_mineiro_1899")
			gs.add_note("O mineiro de madeira inteiro, em 1899: chapéu com lamparina, um braço erguendo a picareta, uma perna com a botina remendada em cruz.")
			gs.commit()
		# A lista vai na legenda (0.7.6): escrita solta na parede, era o único texto do jogo sem papel.
		var parts: Array = ["Chapéu com lamparina", "Um braço erguendo a picareta", "Uma perna com a botina remendada em cruz"]
		return {"open": "zoom", "art": "mineiro_zoom_1899",
			"caption": I18n.t("O mineiro de madeira, inteiro, de pé ao lado da santa.") + "\n" + " · ".join(parts.map(func(t): return I18n.t(t)))}
	if gs.has_flag("mineiro_montado"):
		gs.say("O mineiro de madeira, inteiro de novo. O peito aberto está vazio.")
		return {}
	if gs.selected_item == "cabeca":
		gs.set_flag("cabeca_posta")
		gs.selected_item = ""
		gs.remove_item("cabeca")
		gs.play("drawer")
		gs.say("A cabeça encaixa no pescoço do mineiro como se nunca tivesse saído.")
		gs.commit()
		if _finish_miner(gs):
			return {}
	return {"open": "choice", "id": "mineiro", "title": "Encaixes do mineiro", "options": MINER_PARTS, "columns": 3,
		"caption": "Na parede, mais abaixo, braços e pernas soltos de outros ex-votos. Só um braço e uma perna são deste mineiro."}


static func choose_part(gs, option: String) -> Dictionary:
	if option == RIGHT_ARM:
		gs.set_flag("braco_posto")
	elif option == RIGHT_LEG:
		gs.set_flag("perna_posta")
	else:
		gs.play("lock_fail")
		gs.say(I18n.f("%s: encaixa, mas o mineiro não fica de pé. Não é dele.", I18n.t(option)))
		return {}
	gs.play("drawer")
	gs.say(I18n.f("%s: encaixa firme.", I18n.t(option)))
	gs.commit()
	if _finish_miner(gs):
		return {"close": true}
	return {}


static func _finish_miner(gs) -> bool:
	if not (gs.has_flag("cabeca_posta") and gs.has_flag("braco_posto") and gs.has_flag("perna_posta")):
		return false
	gs.set_flag("mineiro_montado")
	gs.add_note("Montei o mineiro de madeira do meu pai. No peito oco, uma chave de ferro com uma cruz no anel.")
	gs.play("lock_open")
	gs.say("O mineiro fica de pé. No peito, uma tampa se solta: dentro, uma chave de ferro com uma cruz no anel.")
	gs.add_item("chave_cruz")
	gs.commit()
	return true


# --- Ramo C: a madrinha -----------------------------------------------------

static func _parede(gs, past: bool) -> Dictionary:
	var list: Array = EX_VOTOS.duplicate()
	if past:
		list.erase(NEW_EX_VOTO)
		if not gs.has_flag("viu_parede_1899"):
			gs.set_flag("viu_parede_1899")
			gs.add_note("A parede dos milagres em 1899: cabeça de cera, mão de cera, perna de cera, coração de lata, par de olhos de prata, menino de cera e casinha de madeira.")
			gs.commit()
		return {"open": "zoom", "art": "parede_zoom_1899", "overlay": "paper", "data": {"lines": list, "columns": 2, "painted": true},
			"caption": "A parede dos milagres em 1899. Sete ex-votos, cada um com o seu prego."}
	if gs.has_flag("boneca_pega"):
		gs.say("A parede dos milagres. Ficou um prego vazio, onde estava a boneca.")
		return {}
	return {"open": "choice", "id": "ex_votos", "title": "A parede dos milagres", "options": list,
		"art": "parede_zoom_1924", "cells": EX_VOTO_CELLS,
		"caption": "Ex-votos de cera e de madeira, um por prego. Algum deles chegou depois de 1899?"}


static func choose_ex_voto(gs, option: String) -> Dictionary:
	if option != NEW_EX_VOTO:
		gs.play("drawer")
		gs.say(I18n.f("%s: a cera é antiga, o prego enferrujou com ela. Já estava aqui.", I18n.t(option)))
		return {}
	if not gs.has_flag("viu_parede_1899"):
		gs.play("drawer")
		gs.say(I18n.f("%s: não sei dizer se já estava aqui em 1899. Só vendo a parede como era.", I18n.t(option)))
		return {}
	gs.set_flag("boneca_pega")
	gs.add_note("Na parede dos milagres, uma boneca de madeira que não estava lá em 1899. Linha amarela no pescoço. Na base: \"L., nascida no dia da santa. Que viva longe.\"")
	gs.play("pickup")
	gs.say("A boneca de madeira não estava aqui em 1899. A mesma linha amarela do manto, no pescoço. Celeste a pôs aqui depois.")
	gs.add_item("boneca")
	gs.commit()
	return {"close": true}


static func _comoda(gs, past: bool) -> Dictionary:
	if past:
		gs.say("Paramentos dobrados com cuidado. Em cima, o Livro de Batismos, aberto e seco.")
		return {}
	if gs.has_flag("batismo_lido"):
		return baptism_record()
	return {"open": "choice", "id": "batismo_ano", "title": "Livro de Batismos: o ano", "options": _year_options(), "columns": 5,
		"caption": "Na cômoda de paramentos, um volume para cada ano. Que ano procurar?"}


static func _year_options() -> Array:
	var result: Array = []
	for y in YEARS:
		result.append(str(y))
	return result


static func choose_year(gs, option: String) -> Dictionary:
	gs.play("page")
	return {"open": "choice", "id": "batismo_mes_" + option, "title": I18n.f("Livro de Batismos: %s", option),
		"options": MONTHS, "caption": "Os batismos vêm separados por mês."}


static func choose_month(gs, year: String, month: String) -> Dictionary:
	gs.play("page")
	if int(year) != BAPTISM_YEAR or month != BAPTISM_MONTH:
		# Mês em minúscula só no português ("dezembro"); em inglês e alemão o mês tem maiúscula.
		var month_text: String = I18n.t(month)
		if TranslationServer.get_locale().begins_with("pt"):
			month_text = month_text.to_lower()
		gs.say(I18n.f("Batismos de %s de %s: nomes de outras famílias.", [month_text, year]))
		return {}
	if not gs.has_flag("batismo_lido"):
		gs.set_flag("batismo_lido")
		gs.add_note("Livro de Batismos: Lúcia, nascida em 4 de dezembro de 1891, filha de Tomás Vaz, batizada em 8 de dezembro. Padrinhos: Padre Bento e Celeste Monteverde. Celeste é minha madrinha.")
		gs.commit()
	return baptism_record()


static func baptism_record() -> Dictionary:
	return {"open": "zoom", "art": "batismo_zoom", "overlay": "paper",
		"data": {"lines": ["Aos oito dias de dezembro de 1891,", "nesta capela, batizei Lúcia,", "nascida a quatro do mesmo mês,",
			"filha legítima de Tomás Vaz, perfurador.", "Padrinhos: Bento Monteverde, presbítero,", "e Celeste Monteverde."],
			"rects": BATISMO_RECTS, "wrap": true, "max_size": 56, "angles": BATISMO_ANGLES},
		"caption": "Entre as páginas, um santinho de Santa Bárbara. Minha madrinha. Ela não me levou para longe por acaso."}


# --- Ramo B: a confissão ----------------------------------------------------

static func _cortina(gs, past: bool) -> Dictionary:
	if not past:
		gs.say("A cortina do penitente, desbotada. Cheira a mofo e a incenso velho.")
		return {}
	if not gs.has_flag("ouviu_voz"):
		gs.set_flag("ouviu_voz")
		gs.add_note("Em 1899, atrás da grade do confessionário, a voz do coronel: \"Não eram para sair, padre. Nenhum deles. Se a galeria nova abrisse, iam ver o ouro que falta. Mandei o Augusto escrever 'febre', e ninguém pergunta.\"")
		gs.commit()
	return {"open": "zoom", "art": "confessionario_zoom_1899", "fallback": {"art": "confessionario_1899", "region": Rect2(500, 470, 1000, 565)},
		"caption": "Sob a cortina, botas de montaria. Uma voz de homem, baixa: \"...não eram para sair, padre. Nenhum deles. Se a galeria nova abrisse, iam ver o ouro que falta. Mandei o Augusto escrever 'febre', e ninguém pergunta.\" Outra voz: \"Isso não se absolve, Joaquim.\"",
		"action": {"label": "Abrir a cortina", "id": "c4_cortina"}}


static func zoom_action(gs, action_id: String) -> void:
	if action_id != "c4_cortina":
		return
	if not gs.has_flag("passado_resiste_cortina"):
		gs.set_flag("passado_resiste_cortina")
		gs.add_note("Tentei abrir a cortina do confessionário em 1899. O tecido não se moveu. O passado resiste.")
		gs.commit()
	gs.say("Puxo a cortina. O tecido é pedra. O passado resiste.")


static func _genuflexorio(gs, past: bool) -> Dictionary:
	if past:
		gs.say("O genuflexório da família, com o brasão novo. Ninguém se ajoelha nele esta noite.")
		return {}
	if gs.has_flag("exame_ok"):
		gs.say("A gaveta do genuflexório, aberta e vazia.")
		return {}
	var card: Array = []
	for i in NUMERALS.size():
		card.append("%s  %s" % [NUMERALS[i], I18n.t(COMMANDMENTS[i])])
	return {"open": "tabs", "id": "exame", "options": NUMERALS, "lines": card,
		"title": "Exame de consciência",
		"caption": "Entalhado na gaveta: \"O que ele fez, não o que desejou.\" Três abas abrem a gaveta."}


static func try_exame(gs, chosen: Array) -> bool:
	var sorted_choice: Array = chosen.duplicate()
	sorted_choice.sort_custom(func(a, b): return NUMERALS.find(a) < NUMERALS.find(b))
	if sorted_choice != EXAME:
		gs.play("lock_fail")
		gs.say("As abas descem e voltam. A gaveta não se mexe.")
		return false
	gs.set_flag("exame_ok")
	gs.add_note("Exame de consciência do coronel: V, VII e VIII. Matar, furtar, levantar falso testemunho. Na gaveta, a chave de um fecho de livro.")
	gs.play("lock_open")
	gs.say("Matar. Furtar. Levantar falso testemunho. A gaveta se abre: uma chavinha de latão, de fecho de livro.")
	gs.add_item("chave_fecho")
	gs.commit()
	return true


static func _estante(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A estante, vazia. O livro desta noite ainda não foi escrito.")
		return {}
	if not gs.has_flag("tombo_aberto"):
		if gs.selected_item != "chave_fecho":
			gs.play("lock_fail")
			gs.say("O Livro de Tombo, fechado por um fecho de latão com uma fechadura miúda.")
			return {}
		gs.set_flag("tombo_aberto")
		gs.selected_item = ""
		gs.remove_item("chave_fecho")
		gs.play("lock_open")
		gs.commit()
	if gs.selected_item == "grade":
		return {"open": "grade", "page": TOMBO_PAGE}
	if not gs.has_flag("leu_tombo"):
		gs.set_flag("leu_tombo")
		gs.add_note("Livro de Tombo, 15 de agosto de 1899, na letra do Padre Bento: \"Foi a febre, disse o médico.\" Na margem: \"O que ouvi pela grade, só pela grade se lê.\"")
		gs.commit()
	return {"open": "zoom", "art": "tombo_zoom", "overlay": "paper",
		"data": {"lines": _page_lines(I18n.t(TOMBO_PAGE).replace("[", "").replace("]", "")), "columns": 1,
			"art_lines": _two_pages(I18n.t(TOMBO_PAGE).replace("[", "").replace("]", "")),
			"rects": TOMBO_RECTS, "wrap": true, "max_size": 52, "angles": [-12.0, -6.0]},
		"caption": TOMBO_MARGIN}


## Divide a página em duas metades, uma por página do livro aberto. Cada metade é um
## texto corrido que o painel quebra na largura da página; com as linhas curtas do cartão,
## cada linha quebrava de novo e a letra ficava miúda. Sem espaços (chinês, japonês),
## divide pelos caracteres.
static func _two_pages(text: String) -> Array:
	if text.contains(" "):
		var words := text.split(" ")
		var half := words.size() / 2
		return [" ".join(words.slice(0, half)), " ".join(words.slice(half))]
	var mid := text.length() / 2
	return [text.substr(0, mid), text.substr(mid)]


## Quebra a página em linhas curtas para o cartão do zoom.
static func _page_lines(text: String) -> Array:
	var lines: Array = []
	var current := ""
	for word in text.split(" "):
		if current.length() + word.length() > 44 and current != "":
			lines.append(current)
			current = word
		else:
			current = word if current == "" else current + " " + word
	if current != "":
		lines.append(current)
	return lines


static func _portinhola(gs, past: bool) -> Dictionary:
	if past:
		gs.say("A portinhola do padre, fechada. Por baixo dela, a barra de uma batina.")
		return {}
	if gs.has_flag("portinhola_aberta"):
		return Names.find(gs, 19, "Entalhado por dentro da portinhola:")
	if gs.selected_item != "chave_cruz":
		gs.play("lock_fail")
		gs.say("A portinhola do padre, trancada. A fechadura tem a forma de uma cruz.")
		return {}
	gs.set_flag("portinhola_aberta")
	gs.selected_item = ""
	gs.remove_item("chave_cruz")
	gs.add_note("Dentro do confessionário, do lado do padre: a grade que separa quem fala de quem ouve. Ela sai do trilho. Tem uma cruz de duas travessas entalhada numa borda.")
	gs.play("drawer")
	gs.say("A chave da cruz gira. Do lado do padre, a grade de madeira desliza no trilho e sai inteira na minha mão.")
	gs.add_item("grade")
	gs.commit()
	return {}


## Quartos de volta da grade (0 = a cruz entalhada para cima, como a cruz da página).
static func try_grade(gs, quarter_turns: int) -> bool:
	if posmod(quarter_turns, 4) != 0:
		gs.play("lock_fail")
		gs.say("Pelos furos, só palavras soltas. A cruz da grade não está como a da página.")
		return false
	gs.set_flag("leu_grade")
	gs.selected_item = ""
	gs.remove_item("grade")
	gs.add_note("Pela grade, com a cruz para cima, o Livro de Tombo diz: \"A ORDEM FOI DELE. ESTÁ ATRÁS DA CRUZ.\"")
	gs.play("lock_open")
	gs.say(I18n.f("Pelos furos da grade: \"%s\"", I18n.t(GRADE_MESSAGE)))
	gs.commit()
	return true


static func _cruz(gs, id: String, past: bool) -> Dictionary:
	var kind: String = CROSSES[id]
	if id == "pia" and not gs.has_flag("leu_grade"):
		gs.say("A pia de água benta, seca. Na borda, uma cruz de braços iguais.")
		return {}
	if past:
		gs.say("Uma cruz, como todas as outras, nesta noite em que ninguém reza.")
		return {}
	if not gs.has_flag("leu_grade"):
		match kind:
			"latina":
				gs.say("A cruz do altar, de pedra, com o braço de baixo mais comprido.")
			"tau":
				gs.say("Na porta do campanário, uma cruz pintada em forma de T.")
			"lorena":
				gs.say("No alto do confessionário, uma cruz entalhada com duas travessas.")
		return {}
	if kind != "lorena":
		gs.play("lock_fail")
		gs.say("Empurro a cruz. Não cede. A da grade tinha duas travessas; esta não.")
		return {}
	if gs.has_flag("nicho_aberto"):
		gs.say("O nicho atrás da cruz, vazio. Ainda corre um vento frio de lá de dentro.")
		return {}
	gs.set_flag("nicho_aberto")
	gs.add_note("Atrás da cruz de duas travessas, um nicho: a carta lacrada do coronel. E um vento frio, com cheiro de terra molhada.")
	gs.play("coffin")
	gs.say("A cruz de duas travessas gira. Atrás, um nicho na madeira, uma carta lacrada... e um vento frio, com cheiro de terra.")
	gs.add_item("carta_coronel")
	gs.commit()
	return {}


static func stage(gs) -> String:
	for pair in [
		["campanario_aberto", "c4_porta"], ["leu_tabela", "c4_tabela"], ["cordas_ok", "c4_cordas"],
		["dobre_ok", "c4_dobre"], ["mineiro_montado", "c4_mineiro"], ["boneca_pega", "c4_exvoto"],
		["batismo_lido", "c4_batismo"], ["ouviu_voz", "c4_voz"], ["exame_ok", "c4_exame"],
		["leu_tombo", "c4_tombo"], ["portinhola_aberta", "c4_portinhola"], ["leu_grade", "c4_grade"],
		["nicho_aberto", "c4_cruz"],
	]:
		if not gs.has_flag(pair[0]):
			return pair[1]
	return "fim"


static func complete(gs) -> bool:
	return gs.has_flag("nicho_aberto") and gs.has_flag("batismo_lido") and gs.has_flag("ouviu_voz")


## Estado de quem terminou o Capítulo 4 (usado ao começar o Capítulo 5 pelo menu).
static func apply_completed(gs) -> void:
	for flag in ["folheto_pego", "apagador_pego", "folheto_sob_porta", "chave_no_papel", "campanario_aberto", "leu_tabela",
			"viu_viga", "cordas_ok", "dobre_ok", "cabeca_posta", "braco_posto", "perna_posta", "mineiro_montado",
			"leu_tabua", "viu_mineiro_1899", "viu_parede_1899", "boneca_pega", "batismo_lido", "ouviu_voz", "exame_ok",
			"tombo_aberto", "leu_tombo", "portinhola_aberta", "leu_grade", "nicho_aberto"]:
		gs.set_flag(flag)
	for item in ["folheto", "apagador", "cabeca", "chave_cruz", "boneca", "chave_fecho", "grade"]:
		gs.remove_item(item)
	# A carta segue para a mina: a perícia do Cap. 5 (cláusula IV) precisa dela.
	if not gs.has_item("carta_coronel"):
		gs.add_item("carta_coronel")
	gs.add_note("Celeste e o Padre Bento são meus padrinhos. A carta do coronel confessa: a dinamite foi ordem dele.")
