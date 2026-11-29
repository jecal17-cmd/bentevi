extends RefCounted
## Idiomas do jogo. O texto em português escrito no código é a própria chave de
## tradução: as traduções ficam em locale/*.po (geradas por tools/extrair_textos.py).
##
## Labels e botões do Godot traduzem sozinhos o texto que recebem. Este arquivo serve
## para o que o Godot não alcança: textos montados com números ou nomes ("Nome %d de 31")
## e textos desenhados à mão (draw_string). Nesses casos, traduza o molde ANTES de
## preencher, senão o texto montado não bate com nenhuma chave.

## Idiomas oferecidos, na ordem do menu. O nome aparece sempre no próprio idioma.
const LANGUAGES := [
	["pt_BR", "Português"],
	["en", "English"],
	["zh_CN", "简体中文"],
	["zh_TW", "繁體中文"],
	["ja", "日本語"],
	["ko", "한국어"],
]

## Fonte de apoio para os idiomas asiáticos (a Crimson Text só tem o alfabeto latino).
## Cada arquivo foi recortado só com os caracteres usados no jogo (tools/recortar_fonte_cjk.py).
const CJK_FONTS := {
	"zh_CN": "res://assets/fonts/cjk/NotoSerifSC-bentevi.woff2",
	"zh_TW": "res://assets/fonts/cjk/NotoSerifTC-bentevi.woff2",
	"ja": "res://assets/fonts/cjk/NotoSerifJP-bentevi.woff2",
	"ko": "res://assets/fonts/cjk/NotoSerifKR-bentevi.woff2",
}


static func t(text: String) -> String:
	return TranslationServer.translate(text)


## Traduz o molde e depois preenche: f("Nome %d de 31", [3]).
static func f(template: String, args) -> String:
	return TranslationServer.translate(template) % args


static func supported(code: String) -> bool:
	for l in LANGUAGES:
		if l[0] == code:
			return true
	return false


## Primeira abertura: segue o idioma do aparelho; o que o jogo não tem cai no inglês.
static func from_system() -> String:
	var sys := OS.get_locale()
	if sys.begins_with("pt"):
		return "pt_BR"
	if sys.begins_with("zh"):
		# Taiwan, Hong Kong e Macau leem caracteres tradicionais.
		return "zh_TW" if (sys.contains("TW") or sys.contains("HK") or sys.contains("MO") or sys.contains("Hant")) else "zh_CN"
	var lang := OS.get_locale_language()
	return lang if supported(lang) else "en"


static func apply(code: String) -> void:
	TranslationServer.set_locale(code if supported(code) else from_system())


static func is_cjk(code: String) -> bool:
	return CJK_FONTS.has(code)


static func cjk_font(code: String) -> Font:
	if not CJK_FONTS.has(code) or not ResourceLoader.exists(CJK_FONTS[code]):
		return null
	return load(CJK_FONTS[code])
