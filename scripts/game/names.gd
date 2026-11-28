extends RefCounted
## Nomes dos 31 mineiros escondidos nas cenas. Compartilhado por todos os capítulos.

const Content := preload("res://scripts/game/content.gd")


## Registra um nome. Se já foi encontrado, só repete onde estava (quiet = não diz nada).
static func find(gs, index: int, where: String, quiet: bool = false) -> Dictionary:
	if gs.names_found.has(index):
		if not quiet:
			gs.say("%s %s" % [where, Content.MINERS[index].split(",")[0]])
		return {}
	gs.names_found.append(index)
	gs.add_note("Nome %d de 31: %s." % [gs.names_found.size(), Content.MINERS[index]])
	gs.play("name")
	gs.commit()
	return {"open": "name", "index": index, "where": where}
