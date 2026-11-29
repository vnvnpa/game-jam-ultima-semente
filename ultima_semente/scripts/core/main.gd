extends Node
## Cena principal (scenes/main/main.tscn): alterna entre menus e expedição, e
## pausa a expedição quando a janela/aba do navegador perde o foco.
## As cenas de cada tela são configuradas nas propriedades exportadas.

@export_file("*.tscn") var main_menu_scene: String
@export_file("*.tscn") var start_scene: String
@export_file("*.tscn") var lab_scene: String
@export_file("*.tscn") var codex_scene: String
@export_file("*.tscn") var settings_scene: String
@export_file("*.tscn") var credits_scene: String
@export_file("*.tscn") var loading_scene: String
@export_file("*.tscn") var run_scene: String
@export_file("*.tscn") var garden_run_scene: String
@export_file("*.tscn") var heart_run_scene: String
@export_file("*.tscn") var mode_menu_scene: String
@export_file("*.tscn") var fun_infinite_scene: String
@export_file("*.tscn") var fun_horde_scene: String
@export_file("*.tscn") var fun_gears_scene: String
@export_file("*.tscn") var fun_bosses_scene: String

var screen: Control = null
var run: Run = null
var _starting: bool = false
var _level: String = "region"

@onready var ui: CanvasLayer = %Ui


func _ready() -> void:
	get_window().title = "Projeto: Última Semente"
	get_window().focus_exited.connect(_on_focus_lost)
	show_main_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_on_focus_lost()


func _on_focus_lost() -> void:
	if run != null and is_instance_valid(run):
		run.pause_for_focus()


func _set_screen(s: Control) -> void:
	_clear_screen()
	screen = s
	ui.add_child(s)


func _clear_screen() -> void:
	if screen != null and is_instance_valid(screen):
		screen.queue_free()
	screen = null
	get_viewport().gui_release_focus()


func _cleanup_run() -> void:
	if run != null and is_instance_valid(run):
		run.queue_free()
	run = null
	get_tree().paused = false


func show_main_menu() -> void:
	_cleanup_run()
	AudioManager.set_combat_intensity(0.0)
	AudioManager.start_music()
	var m: MainMenuScreen = _inst(main_menu_scene) as MainMenuScreen
	_set_screen(m)
	m.action.connect(_on_menu_action)


func _on_menu_action(id: String) -> void:
	if id == "play":
		_show_play_menu()
	elif id == "lab":
		var l: LabScreen = _inst(lab_scene) as LabScreen
		_set_screen(l)
		l.back_pressed.connect(show_main_menu)
	elif id == "codex":
		var c: CodexScreen = _inst(codex_scene) as CodexScreen
		_set_screen(c)
		c.back_pressed.connect(show_main_menu)
	elif id == "settings":
		var st: SettingsPanel = _inst(settings_scene) as SettingsPanel
		_set_screen(st)
		st.back_pressed.connect(show_main_menu)
	elif id == "credits":
		var cr: CreditsScreen = _inst(credits_scene) as CreditsScreen
		_set_screen(cr)
		cr.back_pressed.connect(show_main_menu)
	elif id == "quit":
		get_tree().quit()


# ------------------------------------------------------ menus de jogo
## Abre uma tela de lista (ModeMenu) já preenchida. Deve ser chamada com o jogo fora de uma expedição.
func _open_mode_menu(title: String, subtitle: String, entries: Array) -> ModeMenu:
	var m: ModeMenu = _inst(mode_menu_scene) as ModeMenu
	_set_screen(m)
	m.setup(title, subtitle, entries)
	return m


## Jogar -> Modo História / Diversão / Voltar.
func _show_play_menu() -> void:
	var m: ModeMenu = _open_mode_menu("JOGAR", "Escolha como quer jogar.", [
		{"id": "story", "label": "Modo História", "hint": "A campanha de Kael: Floresta, Santuário e Coração de Nymara."},
		{"id": "fun", "label": "Diversão", "hint": "Modos livres, sem história."},
	])
	m.picked.connect(_on_play_pick)
	m.back_pressed.connect(show_main_menu)


func _on_play_pick(id: String) -> void:
	if id == "story":
		_show_story_menu()
	elif id == "fun":
		_show_fun_menu()


## Modo História: todas as fases da campanha; as ainda não liberadas aparecem bloqueadas.
func _show_story_menu() -> void:
	var garden_ok: bool = SaveManager.is_garden_unlocked()
	var heart_ok: bool = SaveManager.is_heart_unlocked()
	var garden_hint: String = "Ative 3 mecanismos e derrote o Jardineiro Vazio." if garden_ok else "Bloqueado: conclua a Floresta do Despertar."
	var heart_hint: String = "Destrua as estruturas e decida o destino da Última Semente." if heart_ok else "Bloqueado: conclua o Santuário do Último Jardim."
	var m: ModeMenu = _open_mode_menu("MODO HISTÓRIA", "A campanha de Kael em Nymara, na ordem da jornada.", [
		{"id": "region", "label": "1. Floresta do Despertar", "hint": "Destrua 2 ninhos, abra o Santuário das Raízes e derrote o Guardião."},
		{"id": "garden", "label": "2. Santuário do Último Jardim", "hint": garden_hint, "enabled": garden_ok},
		{"id": "heart", "label": "3. Coração de Nymara", "hint": heart_hint, "enabled": heart_ok},
	])
	m.picked.connect(_on_story_pick)
	m.back_pressed.connect(_show_play_menu)


func _on_story_pick(id: String) -> void:
	if id == "region":
		var s: StartScreen = _inst(start_scene) as StartScreen
		_set_screen(s)
		s.start_pressed.connect(start_run.bind("region"))
		s.back_pressed.connect(_show_story_menu)
	elif id == "garden":
		start_run("garden")
	elif id == "heart":
		start_run("heart")


## Diversão: modos livres (sem história, sem Núcleos). Mostra o recorde de cada um.
func _show_fun_menu() -> void:
	var m: ModeMenu = _open_mode_menu("DIVERSÃO", "Modos livres, sem história: não dão Núcleos nem mudam a campanha. Os recordes ficam salvos.", [
		{"id": "infinite", "label": "Infinito", "hint": _fun_hint("infinite", "Sobreviva sem fim; a pressão só cresce.")},
		{"id": "horde", "label": "Horda", "hint": _fun_hint("horde", "Resista 10 minutos a hordas enormes.")},
		{"id": "gears", "label": "Engrenagens", "hint": _fun_hint("gears", "Ative 12 engrenagens resistindo às ondas.")},
		{"id": "bosses", "label": "Chefes", "hint": _fun_hint("bosses", "Os 3 chefes em sequência, com posto de reposição.")},
	])
	m.picked.connect(_on_fun_pick)
	m.back_pressed.connect(_show_play_menu)


func _fun_hint(mode: String, text: String) -> String:
	var st: Dictionary = SaveManager.fun_stats(mode)
	if int(st["runs"]) <= 0:
		return text
	return "%s  Recorde: %d pts" % [text, int(st["best_score"])]


## As cenas são carregadas só quando usadas e liberadas ao sair: antes, tudo
## (todos os mapas, chefes e menus) ficava na RAM durante a sessão inteira.
func _inst(path: String) -> Node:
	return (load(path) as PackedScene).instantiate()


func _on_fun_pick(id: String) -> void:
	start_run("fun_" + id)


func _fun_scene(level: String) -> String:
	match level:
		"fun_infinite":
			return fun_infinite_scene
		"fun_horde":
			return fun_horde_scene
		"fun_gears":
			return fun_gears_scene
		"fun_bosses":
			return fun_bosses_scene
	return run_scene


func start_run(level: String = "region") -> void:
	if _starting:
		return
	_starting = true
	_level = level
	_cleanup_run()
	_set_screen(_inst(loading_scene) as Control)
	# Dois quadros para a tela de carregamento aparecer antes da geração do mundo.
	await get_tree().process_frame
	await get_tree().process_frame
	var scn_path: String = run_scene
	if level == "garden":
		scn_path = garden_run_scene
	elif level == "heart":
		scn_path = heart_run_scene
	elif level.begins_with("fun_"):
		scn_path = _fun_scene(level)
	var scn: PackedScene = load(scn_path) as PackedScene
	run = scn.instantiate() as Run
	scn = null
	run.request_menu.connect(show_main_menu)
	run.request_restart.connect(func() -> void: start_run(_level))
	run.request_garden.connect(func() -> void: start_run("garden"))
	run.request_heart.connect(func() -> void: start_run("heart"))
	add_child(run)
	_clear_screen()
	_starting = false
