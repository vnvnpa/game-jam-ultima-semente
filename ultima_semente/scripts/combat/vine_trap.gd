class_name VineTrap
extends Node2D
## Aviso e brotar das vinhas do Jardineiro (só visual; o efeito é aplicado pelo Gardener).
## Arte: vine_trap.png (aviso, 128 px = raio 62) e vine_burst.png (4 quadros de 128 px).

const BURST_TIME: float = 0.6

var radius: float = 52.0
var delay: float = 0.8
var t: float = 0.0


func _process(delta: float) -> void:
	t += delta
	if t >= delay + BURST_TIME:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var warn: Texture2D = VineArt.tex("vine_trap")
	var burst: Texture2D = VineArt.tex("vine_burst")
	if warn == null or burst == null:
		_draw_fallback()
		return
	var side: float = 128.0 * radius / 62.0
	var rect: Rect2 = Rect2(-side * 0.5, -side * 0.5, side, side)
	if t < delay:
		var k: float = clampf(t / maxf(delay, 0.001), 0.0, 1.0)
		draw_texture_rect(warn, rect, false, Color(1, 1, 1, 0.45 + 0.55 * k))
		var fs: float = side * maxf(0.05, k)
		draw_texture_rect(warn, Rect2(-fs * 0.5, -fs * 0.5, fs, fs), false, Color(1, 1, 1, 0.5))
		return
	var f: float = clampf((t - delay) / BURST_TIME, 0.0, 1.0)
	var frame: int = mini(3, int(f * 5.0))
	var a: float = 1.0 if f < 0.7 else (1.0 - f) / 0.3
	draw_texture_rect_region(burst, rect, Rect2(float(frame) * 128.0, 0.0, 128.0, 128.0), Color(1, 1, 1, a))


func _draw_fallback() -> void:
	var k: float = clampf(t / maxf(delay, 0.001), 0.0, 1.0)
	if t < delay:
		draw_circle(Vector2.ZERO, radius, Color(0.3, 0.8, 0.2, 0.08 + 0.18 * k))
		draw_circle(Vector2.ZERO, radius * k, Color(0.4, 0.9, 0.25, 0.25))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 36, Color(0.5, 1.0, 0.35, 0.9), 3.0)
		return
	var f: float = clampf((t - delay) / BURST_TIME, 0.0, 1.0)
	for i in 9:
		var a: float = float(i) * TAU / 9.0 + 0.3
		var base: Vector2 = Vector2.from_angle(a) * radius * 0.85
		var tip: Vector2 = Vector2.from_angle(a + 0.8) * radius * 0.2
		draw_line(base, base.lerp(tip, 0.4 + 0.6 * (1.0 - f)), Color(0.45, 0.8, 0.3, 1.0 - f * 0.6), 3.0)
