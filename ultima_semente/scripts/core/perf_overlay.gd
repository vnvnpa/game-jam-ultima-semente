class_name PerfOverlay
extends CanvasLayer
## Medidor de desempenho (tecla F3): FPS, tempo de quadro, RAM do jogo,
## memória de texturas/vídeo, nós e qualidade atual. Use para medir no PC fraco.
## Obs.: na exportação "release" a Godot não rastreia RAM estática (mostra 0);
## aí use o Gerenciador de Tarefas ou exporte com "Debug" só para medir.

var _label: Label = null
var _t: float = 0.0


func _init() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _ready() -> void:
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label.add_theme_font_size_override("font_size", 12)
	_label.add_theme_color_override("font_color", Color(0.7, 1.0, 0.8))
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	add_child(_label)
	# Canto inferior direito, para não cobrir o HUD do jogo.
	_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_label.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_label.offset_right = -12.0
	_label.offset_bottom = -44.0


func _unhandled_key_input(event: InputEvent) -> void:
	var k: InputEventKey = event as InputEventKey
	if k != null and k.pressed and not k.echo and k.physical_keycode == KEY_F3:
		visible = not visible
		_t = 99.0


func _count_children(node_name: String) -> int:
	var n: Node = get_tree().root.find_child(node_name, true, false)
	return n.get_child_count() if n != null else 0


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	if _t < 0.5:
		return
	_t = 0.0
	var mb: float = 1048576.0
	var cap: int = int(SaveManager.get_setting("fps_cap"))
	_label.text = "FPS %d (%.1f ms)  •  física %.1f ms  •  lógica %d Hz\nLimite %s  •  VSync %s  •  %s  •  %s\nRAM %.0f MB (pico %.0f)  •  Texturas %.0f MB  •  Vídeo %.0f MB\nNós %d  •  Draw calls %d  •  Inimigos %d  •  Projéteis %d  •  Drops %d" % [
		Engine.get_frames_per_second(),
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		Engine.physics_ticks_per_second,
		"sem" if cap == 0 else str(cap),
		"ligado" if bool(SaveManager.get_setting("vsync")) else "desligado",
		str(Quality.LEVEL_NAMES.get(Quality.level, Quality.level)),
		"720p fixo" if Quality.pixel_render else "nítido",
		float(OS.get_static_memory_usage()) / mb,
		float(OS.get_static_memory_peak_usage()) / mb,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / mb,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / mb,
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		_count_children("Enemies"),
		_count_children("Projectiles"),
		_count_children("Drops"),
	]
