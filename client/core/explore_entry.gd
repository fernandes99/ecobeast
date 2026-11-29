class_name ExploreEntry
extends RefCounted
## A entrada no mapa sorteado (explore-intro/02 RF-01): na primeira vez, passa pela
## apresentação; depois, vai direto ao mapa.

const INTRO_MARK := "intro_explorar"


static func open_random() -> void:
	if Story.has_mark(INTRO_MARK):
		Router.go_to(&"exploration")
	else:
		Router.push(&"explore_intro")
