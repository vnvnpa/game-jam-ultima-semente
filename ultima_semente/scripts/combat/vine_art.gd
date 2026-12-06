class_name VineArt
extends RefCounted
## Texturas em pixel art das vinhas e do buraco da Minhoca (geradas por tools/gen_vines_pixel.py).
## Se a Godot ainda não importou o PNG, devolve null e quem chama desenha o visual simples antigo.

static var _cache: Dictionary = {}


static func tex(id: String) -> Texture2D:
	if _cache.has(id):
		return _cache[id]
	var path: String = "res://assets/art/fx/%s.png" % id
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		t = load(path) as Texture2D
	_cache[id] = t
	return t
