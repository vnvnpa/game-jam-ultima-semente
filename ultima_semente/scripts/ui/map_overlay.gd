class_name MapOverlay
extends Control
## Mapa em tela cheia (tecla M). Não pausa o jogo. Recursos e ruínas só
## aparecem se já descobertos ou dentro do alcance do Sentido Biológico /
## Scanner de Ruínas.

const MAP_W: float = 720.0
const MAP_H: float = 520.0

## Título, nome do chefe e legenda de cada fase (level_id do Run).
const LEVEL_TITLES: Dictionary = {
	"region": "MAPA DE NYMARA",
	"garden": "MAPA — SANTUÁRIO DO ÚLTIMO JARDIM",
	"heart": "MAPA — CORAÇÃO DE NYMARA",
}
const MODE_TITLES: Dictionary = {
	"infinite": "MAPA — MODO INFINITO",
	"horde": "MAPA — MODO HORDA",
	"gears": "MAPA — MODO ENGRENAGENS",
	"bosses": "MAPA — ARENA DOS CHEFES",
}
const BOSS_LABELS: Dictionary = {"region": "Guardião", "garden": "Jardineiro", "heart": "Núcleo", "arena": "Arena"}
const LEGEND: Dictionary = {
	"region": ["Laranja: você   Azul: ar pressurizado   Magenta: zona contaminada", "Rosa: ninho   Roxo: ruína   Roxo escuro: muralha"],
	"garden": ["Laranja: você   Azul: ar pressurizado   Magenta: zona contaminada", "Dourado: mecanismo (verde = ativo)   Roxo: registro   Roxo escuro: muralha"],
	"heart": ["Laranja: você   Azul: Câmara de Acesso (ar seguro)", "Vermelho: estrutura do Núcleo   Roxo: registro"],
	"arena": ["Laranja: você   Azul: Posto da Arena (ar seguro e terminal)", "Círculo roxo: arena dos chefes (desperta ao se aproximar)"],
}

var run: Run = null
var _marks: Dictionary = {}


func setup(r: Run) -> void:
	run = r


func _process(_delta: float) -> void:
	if visible:
		queue_redraw()


## Marca em pixel art centrada em `pos` (posição arredondada para não "tremer").
func _mark(mark_name: String, pos: Vector2, tint: Color = Color.WHITE) -> void:
	if not _marks.has(mark_name):
		_marks[mark_name] = load("res://assets/art/ui/mark_%s.png" % mark_name) as Texture2D
	var tx: Texture2D = _marks[mark_name]
	if tx != null:
		draw_texture(tx, (pos - tx.get_size() * 0.5).round(), tint)


func _w2m(p: Vector2, origin: Vector2) -> Vector2:
	var s: float = MAP_W / WorldLayout.WORLD_RECT.size.x
	return origin + p * s


func _draw() -> void:
	if run == null or run.player == null:
		return
	var vs: Vector2 = get_viewport_rect().size
	var origin: Vector2 = (vs - Vector2(MAP_W, MAP_H)) * 0.5
	var s: float = MAP_W / WorldLayout.WORLD_RECT.size.x
	draw_style_box(UIKit.get_theme().get_stylebox(&"panel", &"ModalPanel"), Rect2(origin - Vector2(26, 54), Vector2(MAP_W + 52, MAP_H + 118)))
	var font: Font = UIKit.font()
	draw_string(font, origin + Vector2(0, -16), "%s — [%s] fechar" % [str(MODE_TITLES.get(run.game_mode, LEVEL_TITLES.get(run.level_id, "MAPA DE NYMARA"))), GameManager.key_text("map")], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UIKit.COL_ACCENT)
	# regiões
	for rg in WorldLayout.regions:
		var rz: RegionZone = rg
		var rr: Rect2 = rz.get_rect()
		draw_rect(Rect2(origin + rr.position * s, rr.size * s), rz.map_color)
		draw_rect(Rect2(origin + rr.position * s, rr.size * s), Color(1, 1, 1, 0.16), false, 1.0)
		draw_string(font, origin + rr.position * s + Vector2(10, 20), rz.region_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.9, 1, 0.9))
	for hz in WorldLayout.hostile_zones:
		var rect: Rect2 = (hz as HostileZone).get_rect()
		draw_rect(Rect2(origin + rect.position * s, rect.size * s), Color(0.7, 0.15, 0.6, 0.45))
		draw_rect(Rect2(origin + rect.position * s, rect.size * s), Color(1.0, 0.4, 0.9), false, 1.0)
	for wr in run.map.wall_rects:
		var wrect: Rect2 = wr
		draw_rect(Rect2(origin + wrect.position * s, wrect.size * s), Color(0.5, 0.25, 0.55))
	# Barreira: só existe de verdade nas fases com portão (no Coração ela fica fora do mundo, já aberta).
	if WorldLayout.WORLD_RECT.has_point(run.map.gate.global_position):
		var grect: Rect2 = run.map.gate.get_rect()
		var gate_col: Color = Color(1.0, 0.4, 0.4) if not run.map.gate.is_open else Color(0.4, 1.0, 0.5)
		draw_rect(Rect2(origin + grect.position * s, grect.size * s), gate_col)
	for stn in WorldLayout.stations:
		var st: Station = stn
		_mark("station", _w2m(st.global_position, origin))
	var arena: BossArena = WorldLayout.boss_arena
	if arena != null:
		draw_circle(_w2m(arena.global_position, origin), arena.ring_radius * s, Color(0.7, 0.4, 0.9, 0.18))
		var blabel: String = str(BOSS_LABELS.get(run.level_id, "Chefe"))
		var bsz: Vector2 = font.get_string_size(blabel, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
		draw_string(font, (_w2m(arena.global_position, origin) + Vector2(-bsz.x * 0.5, 6.0)).round(), blabel, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.95, 0.8, 1.0))
	var ppos: Vector2 = run.player.global_position
	var reveal: float = run.state.stat("reveal_radius")
	var scanner: bool = run.state.has_special("scanner")
	# ruínas
	for it in run.interactables:
		var poi: Interactable = it
		if poi.kind == "mechanism":
			var mcol: Color = Color(0.4, 0.95, 0.5) if poi.used else Color(1.0, 0.8, 0.3)
			_mark("cache", _w2m(poi.global_position, origin), mcol)
			continue
		if poi.kind != "poi":
			continue
		var known: bool = run.state.discovered_pois.has(poi.ref_id)
		var visible_poi: bool = known or scanner or (reveal > 0.0 and ppos.distance_to(poi.global_position) < reveal)
		if visible_poi:
			var pcol: Color = Color(0.55, 0.5, 0.6) if known else Color(0.85, 0.55, 1.0)
			_mark("poi", _w2m(poi.global_position, origin), pcol)
	# ninhos
	for e in run.enemies:
		if not is_instance_valid(e):
			continue
		var en: Enemy = e
		if en.alive and en.data.id == "estrutura_raiz":
			_mark("nest", _w2m(en.global_position, origin), Color(1.0, 0.35, 0.35))
			continue
		if en.alive and en.data.comportamento == "ninho" and (en.seen or (reveal > 0.0 and ppos.distance_to(en.global_position) < reveal)):
			_mark("nest", _w2m(en.global_position, origin))
	# caches (apenas com Sentido Biológico)
	if reveal > 0.0:
		for ch in run.drops_node.get_children():
			var pk: BiomassPickup = ch as BiomassPickup
			if pk != null and pk.persistent and ppos.distance_to(pk.global_position) < reveal:
				_mark("cache", _w2m(pk.global_position, origin))
	# jogador
	var pm: Vector2 = _w2m(ppos, origin)
	_mark("player", pm)
	var legend: Array = LEGEND.get(run.level_id, LEGEND["region"])
	for i in legend.size():
		draw_string(font, origin + Vector2(0, MAP_H + 22 + 20 * i), str(legend[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UIKit.COL_DIM)
