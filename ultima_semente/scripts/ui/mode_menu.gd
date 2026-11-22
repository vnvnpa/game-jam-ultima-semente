class_name ModeMenu
extends Control
## Menu de lista reutilizável (Jogar, Modo História, Diversão): título, subtítulo e
## uma opção por botão. Opções bloqueadas ficam apagadas e mostram como liberar.
## Layout em scenes/ui/mode_menu.tscn; os botões nascem de list_button.tscn.
## Teclado/gamepad: setas + Enter; Esc (ou B) volta.

signal picked(id: String)
signal back_pressed

@export var button_scene: PackedScene

var _buttons: Array = []

@onready var title_label: Label = %Title
@onready var subtitle_label: Label = %Subtitle
@onready var list_box: VBoxContainer = %ListBox
@onready var back_button: Button = %BackButton


func _ready() -> void:
	back_button.focus_mode = Control.FOCUS_ALL
	back_button.pressed.connect(func() -> void: back_pressed.emit())
	UIKit.wire_buttons(self)


## entries: lista de {"id": String, "label": String, "hint": String (opcional), "enabled": bool (opcional, padrão true)}.
## Deve ser chamado depois de a tela entrar na árvore.
func setup(title: String, subtitle: String, entries: Array) -> void:
	title_label.text = title
	subtitle_label.text = subtitle
	subtitle_label.visible = subtitle != ""
	UIKit.clear_children(list_box)
	_buttons.clear()
	var first: Button = null
	for e in entries:
		var d: Dictionary = e
		var enabled: bool = bool(d.get("enabled", true))
		var hint: String = str(d.get("hint", ""))
		var b: Button = button_scene.instantiate() as Button
		b.text = str(d["label"]) + (("\n" + hint) if hint != "" else "")
		b.focus_mode = Control.FOCUS_ALL
		b.disabled = not enabled
		b.custom_minimum_size = Vector2(0.0, 66.0)
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(_on_pick.bind(str(d["id"])))
		list_box.add_child(b)
		_buttons.append(b)
		if enabled and first == null:
			first = b
	UIKit.wire_buttons(list_box)
	if first != null:
		first.call_deferred("grab_focus")
	else:
		back_button.call_deferred("grab_focus")


func _on_pick(id: String) -> void:
	picked.emit(id)


func entry_count() -> int:
	return _buttons.size()


func enabled_count() -> int:
	var n: int = 0
	for b in _buttons:
		if not (b as Button).disabled:
			n += 1
	return n


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back_pressed.emit()
