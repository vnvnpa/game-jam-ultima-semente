extends SceneTree
## Teste de fumaça dos modos de DIVERSÃO. Rode na raiz do projeto:
##   godot --headless --path . -s res://tools/smoke_fun.gd
## Para cada modo (Infinito, Horda, Engrenagens, Chefes): carrega a cena, confere as regras,
## força a vitória/derrota e verifica recordes e que a campanha (Núcleos, estatísticas) não muda.
## Faz backup e restaura o seu salvamento ao final.

const MODES: Array = [
	["infinite", "res://scenes/world/fun_infinite_run.tscn"],
	["horde", "res://scenes/world/fun_horde_run.tscn"],
	["gears", "res://scenes/world/fun_gears_run.tscn"],
	["bosses", "res://scenes/world/fun_bosses_run.tscn"],
]

var run: Run = null
var mi: int = -1
var f: int = 0
var step: int = 0
var stats_runs_before: int = 0
var nuclei_before: int = 0
var backup: PackedByteArray = PackedByteArray()
var had_save: bool = false
var failures: Array = []


func _initialize() -> void:
	had_save = FileAccess.file_exists(SaveManager.SAVE_PATH)
	if had_save:
		backup = FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	print("[fun] iniciando")
	var d: Dictionary = SaveManager._sanitize({"fun": {"infinite": {"runs": -5, "best_score": "x", "best_time": 12.5}, "inexistente": {"runs": 3}}})
	_check((d["fun"] as Dictionary).has("infinite") and not (d["fun"] as Dictionary).has("inexistente"), "save: só modos conhecidos")
	_check(int(d["fun"]["infinite"]["runs"]) == 0 and int(d["fun"]["infinite"]["best_score"]) == 0 and is_equal_approx(float(d["fun"]["infinite"]["best_time"]), 12.5), "save: valores inválidos saneados")
	_start_next()


func _check(cond: bool, msg: String) -> void:
	if cond:
		print("[fun] ok: ", msg)
	else:
		failures.append(msg)
		printerr("[fun] FALHA: ", msg)


func _mode() -> String:
	return str(MODES[mi][0])


func _start_next() -> void:
	if run != null and is_instance_valid(run):
		paused = false
		run.queue_free()
	run = null
	mi += 1
	if mi >= MODES.size():
		return
	f = 0
	step = 0
	var scn: PackedScene = load(str(MODES[mi][1]))
	_check(scn != null, "%s: cena carrega" % _mode())
	stats_runs_before = int((SaveManager.data["stats"] as Dictionary)["runs"])
	nuclei_before = SaveManager.get_nuclei()
	run = scn.instantiate() as Run
	root.add_child(run)


func _has_ship() -> bool:
	for it in run.interactables:
		if (it as Interactable).kind == "ship":
			return true
	return false


func _campaign_untouched() -> void:
	_check(int((SaveManager.data["stats"] as Dictionary)["runs"]) == stats_runs_before, "%s: estatísticas da campanha intactas" % _mode())
	_check(SaveManager.get_nuclei() == nuclei_before, "%s: Núcleos intactos" % _mode())


func _process(_delta: float) -> bool:
	if run == null or not is_instance_valid(run):
		return true
	f += 1
	if f > 1800:
		_check(false, "%s: tempo esgotado" % _mode())
		_start_next()
		return false
	if f == 5:
		_check(run.game_mode == _mode() and run.fun != null and run.fun.mode == _mode(), "%s: game_mode e FunMode" % _mode())
		_check(run.objective_text() != "", "%s: objetivo no HUD" % _mode())
		_check(_has_ship() == (_mode() == "infinite"), "%s: nave de extração só no Infinito" % _mode())
	match _mode():
		"infinite":
			_t_infinite()
		"horde":
			_t_horde()
		"gears":
			_t_gears()
		"bosses":
			_t_bosses()
	return false


func _t_infinite() -> void:
	if f == 5:
		_check(run.director.profile != null and run.director.profile.id == "infinito", "infinito: perfil de ondas")
	elif f == 8:
		run.state.run_time = 301.0
	elif f == 20:
		_check(run.fun._milestone >= 1, "infinito: marco de 5 minutos")
		run.on_player_died("teste")
	elif f == 22:
		_check(run.ended and str(run.summary["reason"]) == "death" and int(run.summary["score"]) > 0, "infinito: derrota com pontuação")
		_check(int(SaveManager.fun_stats("infinite")["runs"]) >= 1 and float(SaveManager.fun_stats("infinite")["best_time"]) >= 301.0, "infinito: recorde salvo")
		_campaign_untouched()
		_start_next()


func _t_horde() -> void:
	if f == 5:
		_check(run.director.profile != null and run.director.profile.id == "horda", "horda: perfil de ondas")
		_check(run.director.profile.limite_maximo >= 80, "horda: limite alto de inimigos")
	elif f == 8:
		run.state.run_time = run.fun.horde_target_time + 1.0
	elif f == 15:
		_check(run.fun.finished, "horda: vence ao sobreviver o tempo")
		run.fun.tick(2.0)
	elif f == 16:
		_check(run.ended and bool(run.summary["cleared"]) and str(run.summary["reason"]) == "fun_clear", "horda: fim com vitória")
		_check(int(SaveManager.fun_stats("horde")["clears"]) >= 1, "horda: conclusão registrada")
		_campaign_untouched()
		_start_next()


func _t_gears() -> void:
	if f == 5:
		var n: int = 0
		for it in run.interactables:
			if (it as Interactable).kind == "mechanism":
				n += 1
		_check(n == 12 and run.objectives != null and run.objectives.required == 12, "engrenagens: 12 mecanismos e meta 12")
	elif f == 8:
		for it in run.interactables:
			var m: Interactable = it
			if m.kind == "mechanism":
				run.objectives.activated.append(m.ref_id)
	elif f == 15:
		_check(run.fun.finished, "engrenagens: conclui ao ativar todas")
		run.fun.tick(2.0)
	elif f == 16:
		_check(run.ended and bool(run.summary["cleared"]) and int(run.summary["part"]) == 12, "engrenagens: vitória 12/12")
		_campaign_untouched()
		_start_next()


func _t_bosses() -> void:
	if f == 5:
		_check(run.director.process_mode == Node.PROCESS_MODE_DISABLED, "chefes: sem ondas")
		_check(WorldLayout.boss_arena != null and run.boss == null, "chefes: arena pronta, nenhum chefe ainda")
	elif f == 8:
		run.player.global_position = WorldLayout.boss_arena.global_position + Vector2(0.0, 300.0)
		run.fun.wait_t = 0.0
	if f < 10:
		return
	match step:
		0:
			if run.boss != null:
				_check(run.boss.data.id == "guardiao_raizes", "chefes: 1º é o Guardião")
				run.boss_immune_time = 0.0
				run.boss.take_damage(999999.0)
				step = 1
		1:
			if run.boss == null and run.fun.boss_index == 1:
				_check(not run.ended and run.state.nuclei_gained == 0, "chefes: sem fim de fase nem Núcleos")
				run.fun.wait_t = 0.0
				step = 2
		2:
			if run.boss != null:
				_check(run.boss.data.id == "jardineiro_vazio", "chefes: 2º é o Jardineiro")
				run.boss.die()
				step = 3
		3:
			if run.boss == null and run.fun.boss_index == 2:
				run.fun.wait_t = 0.0
				step = 4
		4:
			if run.boss != null:
				_check(run.boss is HeartBoss, "chefes: 3º é o Coração")
				var h: HeartBoss = run.boss as HeartBoss
				run.boss_immune_time = 0.0
				h.stage = 3
				h.hp = 5.0
				h.take_damage(99999.0)
				step = 5
		5:
			if run.ended:
				_check(bool(run.summary["cleared"]) and int(run.summary["part"]) == 3 and int(run.summary["part_total"]) == 3, "chefes: vitória 3/3")
				_check(run.final_choice == "restaurar", "chefes: decisão do Coração resolvida sozinha")
				_check(int(SaveManager.fun_stats("bosses")["clears"]) >= 1, "chefes: conclusão registrada")
				_campaign_untouched()
				_start_next()


func _finalize() -> void:
	if had_save:
		var fa: FileAccess = FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
		if fa != null:
			fa.store_buffer(backup)
			fa.close()
	elif FileAccess.file_exists(SaveManager.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH))
	print("[fun] concluído. Falhas: ", failures.size())
