extends RefCounted
## Procura uma imagem em assets/art/ (JPG ou PNG). Devolve null se não houver,
## para a interface cair na arte provisória desenhada em código.
##
## Imagens com texto pintado têm versão por idioma: nome_<idioma> (ex.: coroa_zoom_ja).
## Fora do português, sem versão própria, usa a inglesa (nome_en), que todo
## jogador de fora do Brasil lê melhor que o português.

const FOLDER := "res://assets/art/"


static func load_art(name: String) -> Texture2D:
	var code := TranslationServer.get_locale()
	var names := [name] if code.begins_with("pt") else [name + "_" + code, name + "_en", name]
	for n in names:
		for ext in [".jpg", ".png"]:
			var path: String = FOLDER + n + ext
			if ResourceLoader.exists(path):
				return load(path)
	return null
