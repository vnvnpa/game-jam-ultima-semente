class_name VineFx
extends Node2D
## Vinhas enroladas no Kael enquanto ele está preso (Player.vine_time > 0).
## Arte: vine_bind.png (4 quadros de 48 px, centro = posição do Kael).

var player: Player = null
var t: float = 0.0


func _ready() -> void:
	z_index = 3


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func _draw() -> void:
	if player == null or not is_instance_valid(player):
		return
	var k: float = clampf(player.vine_time / maxf(player.vine_duration, 0.01), 0.0, 1.0)
	var tex: Texture2D = VineArt.tex("vine_bind")
	if tex != null:
		var frame: int = int(t * 6.0) % 4
		draw_texture_rect_region(tex, Rect2(-24.0, -24.0, 48.0, 48.0), Rect2(float(frame) * 48.0, 0.0, 48.0, 48.0))
	else:
		for i in 7:
			var a: float = float(i) * TAU / 7.0 + sin(t * 2.0 + float(i)) * 0.15
			var p1: Vector2 = Vector2.from_angle(a) * 20.0
			var p3: Vector2 = Vector2.from_angle(a - 0.4) * 11.0 + Vector2(0, 4)
			draw_line(p1, p3, Color(0.28, 0.5, 0.18), 3.0)
	# tempo restante: arco verde no chão, em volta dos pés
	draw_arc(Vector2(0, 8), 20.0, -PI * 0.5, -PI * 0.5 + TAU * k, 28, Color(0.6, 1.0, 0.4, 0.9), 2.0)
