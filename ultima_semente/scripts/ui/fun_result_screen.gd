class_name FunResultScreen
extends Control
## Resultado de uma partida de Diversão (vitória, derrota ou extração) com pontuação e recordes.
## Layout em scenes/ui/fun_result_screen.tscn; as linhas de dados são criadas aqui.

signal restart_pressed
signal menu_pressed

@onready var title_label: Label = %Title
@onready var sub_label: Label = %SubLabel
@onready var record_label: Label = %RecordLabel
@onready var rows: GridContainer = %Rows
@onready var restart_button: Button = %RestartButton
@onready var menu_button: Button = %MenuButton


func _ready() -> void:
	restart_button.pressed.connect(func() -> void: restart_pressed.emit())
	menu_button.pressed.connect(func() -> void: menu_pressed.emit())
	UIKit.wire_buttons(self)


func setup(s: Dictionary) -> void:
	var reason: String = str(s.get("reason", "death"))
	var cleared: bool = bool(s.get("cleared", false))
	var mode: String = str(s.get("game_mode", ""))
	var title: String = "EXPEDIÇÃO ENCERRADA"
	if cleared:
		title = "MODO CONCLUÍDO"
	elif reason == "death":
		title = "VOCÊ MORREU"
	title_label.text = title
	sub_label.text = "Diversão — %s" % str(s.get("mode_label", ""))
	record_label.visible = bool(s.get("new_record", false))
	UIKit.clear_children(rows)
	_row("Pontuação", str(int(s.get("score", 0))), true)
	_row("Tempo", GameManager.format_time(float(s.get("time", 0.0))))
	_row("Criaturas derrotadas", str(int(s.get("kills", 0))))
	_row("Nível alcançado", str(int(s.get("level", 1))))
	if s.has("part_total"):
		var label: String = "Engrenagens ativadas" if mode == "gears" else "Chefes derrotados"
		_row(label, "%d/%d" % [int(s.get("part", 0)), int(s.get("part_total", 0))])
	var best: Dictionary = SaveManager.fun_stats(mode)
	_row("Recorde de pontos", str(int(best["best_score"])), true)
	if float(best["best_clear_time"]) > 0.0:
		_row("Melhor tempo (concluído)", GameManager.format_time(float(best["best_clear_time"])), true)
	elif mode == "infinite":
		_row("Maior sobrevivência", GameManager.format_time(float(best["best_time"])), true)
	restart_button.call_deferred("grab_focus")


func _row(key: String, value: String, accent: bool = false) -> void:
	var k: Label = Label.new()
	k.text = key
	k.theme_type_variation = &"DimLabel"
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v: Label = Label.new()
	v.text = value
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if accent:
		v.theme_type_variation = &"AccentLabel"
	rows.add_child(k)
	rows.add_child(v)
