extends SceneTree
## Teste do Broto Voraz, dos bolsões de ar e das invocações dos chefes.
##   godot --headless --path . -s res://tools/smoke_broto.gd
## Faz backup/restauração do seu salvamento.

var run: Run = null
var f: int = 0
var backup: PackedByteArray = PackedByteArray()
var had_save: bool = false
var failures: Array = []
var larva: Enemy = null
var broto: Enemy = null
var before_n: int = 0


func _initialize() -> void:
	had_save = FileAccess.file_exists(SaveManager.SAVE_PATH)
	if had_save:
		backup = FileAccess.get_file_as_bytes(SaveManager.SAVE_PATH)
	print("[broto] iniciando")
	run = (load("res://scenes/world/fun_horde_run.tscn") as PackedScene).instantiate() as Run
	root.add_child(run)


func _check(cond: bool, msg: String) -> void:
	if cond:
		print("[broto] ok: ", msg)
	else:
		failures.append(msg)
		printerr("[broto] FALHA: ", msg)


func _process(_delta: float) -> bool:
	f += 1
	if run == null or not is_instance_valid(run):
		return true
	var st: Station = WorldLayout.stations[0] if not WorldLayout.stations.is_empty() else null
	if f == 5:
		var d: EnemyData = GameData.enemies.get("broto_voraz")
		_check(d != null, "dados do Broto Voraz carregados")
		if d != null:
			_check(d.entra_em_bolsao and d.frames != null and d.grupo_max > 1, "Broto: entra em bolsão, tem sprite e bando")
		_check(st != null, "há estação no mapa")
	elif f == 10 and st != null:
		larva = run.spawn_enemy("larva_fertil", st.global_position, 1.0)
		broto = run.spawn_enemy("broto_voraz", st.global_position, 1.0)
	elif f == 13 and st != null:
		_check(not WorldLayout.in_safe(larva.global_position), "Larva é barrada pela bolha")
		_check(WorldLayout.in_safe(broto.global_position), "Broto atravessa a bolha")
		larva.die()
		broto.die()
		run.player.global_position = Vector2(1500, 1300)
		run.player.latch_immunity = 0.0
	elif f == 20:
		broto = run.spawn_enemy("broto_voraz", run.player.global_position, 1.0)
	elif f == 24:
		_check(run.player.is_latched() and broto.latched, "Broto agarra o jogador")
		_check(is_equal_approx(run.player.latch_time, 0.8) or run.player.latch_time <= 0.8, "prisão de até 0,8 s")
		broto.die()
	elif f == 27:
		_check(not run.player.is_latched(), "matar o Broto solta o jogador")
		_check(run.player.latch_immunity > 0.0, "respiro depois de soltar")
		run.player.latch_immunity = 0.0
		broto = run.spawn_enemy("broto_voraz", run.player.global_position, 1.0)
	elif f == 31:
		_check(run.player.is_latched(), "agarra de novo")
		run.player.use_dash()
	elif f == 34:
		_check(not run.player.is_latched() and not broto.latched, "Ruptura Celular solta o Broto")
		broto.die()
	elif f == 40:
		run.player.latch_immunity = 0.0
		var made: Array = run.spawn_pack("broto_voraz", run.player.global_position + Vector2(500, 0), 40, 80.0, 1.0, true)
		var d2: EnemyData = GameData.enemies["broto_voraz"]
		_check(run.count_alive("broto_voraz") <= d2.max_vivos, "bando respeita max_vivos")
		var no_xp: bool = true
		for e in made:
			if (e as Enemy).xp_value != 0:
				no_xp = false
		_check(no_xp, "Brotos invocados não rendem XP")
		for e in run.enemies.duplicate():
			if is_instance_valid(e) and (e as Enemy).alive and (e as Enemy).data.id == "broto_voraz":
				(e as Enemy).die()
	elif f == 50:
		if run.spawn_boss("guardiao_raizes"):
			var b: Boss = run.boss as Boss
			before_n = run.count_alive("broto_voraz")
			b._pattern_summon()
			_check(run.count_alive("broto_voraz") - before_n >= 1, "chefe invoca Brotos Vorazes")
	elif f == 60 and st != null:
		run.player.global_position = st.global_position
		run.director.pocket_t = 0.01
		before_n = run.count_alive("broto_voraz")
	elif f == 64:
		_check(run.count_alive("broto_voraz") > before_n, "quem se esconde no bolsão recebe bando de Brotos")
	elif f == 70:
		return true
	return false


func _finalize() -> void:
	if had_save:
		var fa: FileAccess = FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
		if fa != null:
			fa.store_buffer(backup)
			fa.close()
	elif FileAccess.file_exists(SaveManager.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SaveManager.SAVE_PATH))
	print("[broto] concluído. Falhas: ", failures.size())
