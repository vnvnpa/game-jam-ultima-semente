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
var worm: Enemy = null
var hp_mark: float = 0.0
var pos_mark: Vector2 = Vector2.ZERO
var para: Enemy = null
var proj_mark: int = 0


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
		broto.noticed = true
	elif f == 13 and st != null:
		_check(not WorldLayout.in_safe(larva.global_position), "Larva é barrada pela bolha")
		_check(WorldLayout.in_safe(broto.global_position), "Broto atravessa a bolha")
		larva.die()
		broto.die()
		run.player.global_position = Vector2(1500, 1300)
		run.player.latch_immunity = 0.0
	elif f == 20:
		broto = run.spawn_enemy("broto_voraz", run.player.global_position, 1.0)
		broto.noticed = true
	elif f == 24:
		_check(run.player.is_latched() and broto.latched, "Broto agarra o jogador")
		_check(is_equal_approx(run.player.latch_time, 0.8) or run.player.latch_time <= 0.8, "prisão de até 0,8 s")
		broto.die()
	elif f == 27:
		_check(not run.player.is_latched(), "matar o Broto solta o jogador")
		_check(run.player.latch_immunity > 0.0, "respiro depois de soltar")
		run.player.latch_immunity = 0.0
		broto = run.spawn_enemy("broto_voraz", run.player.global_position, 1.0)
		broto.noticed = true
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
		for e in run.enemies.duplicate():
			if is_instance_valid(e) and (e as Enemy).alive and not (e as Enemy).is_boss:
				(e as Enemy).despawn()
		var dk: EnemyData = GameData.enemies.get("minhoca_kaizen")
		_check(dk != null, "dados da Minhoca Kaizen carregados")
		if dk != null:
			_check(dk.entra_em_bolsao and dk.frames != null, "Minhoca: entra em bolsão e tem sprite")
		run.player.global_position = Vector2(1500, 1300)
		run.player.latch_immunity = 0.0
		worm = run.spawn_enemy("minhoca_kaizen", run.player.global_position + Vector2(8, 0), 1.0)
	elif f == 76:
		_check(worm != null and worm.victims == 1 and worm.mode == 1, "Minhoca ataca a 1ª vítima com prisão")
		_check(run.player.is_latched() and worm.latched, "Minhoca prende o jogador")
		_check(run.player.latch_time > 4.0, "1ª prisão dura mais que a normal (faminta)")
		worm.die()
	elif f == 80:
		_check(not run.player.is_latched(), "matar a Minhoca solta o jogador")
		run.player.apply_bleed(3.0, 4.0)
		hp_mark = run.player.hp
	elif f == 110:
		_check(run.player.hp < hp_mark, "sangramento tira vida")
		run.player.bleed_t = 0.0
		run.player.apply_throw(Vector2.RIGHT, 280.0, 0.4, 20.0)
		pos_mark = run.player.global_position
		hp_mark = run.player.hp
	elif f == 140:
		_check(run.player.global_position.x > pos_mark.x + 100.0, "arremesso do Guardião move o jogador")
		_check(run.player.hp < hp_mark, "queda do arremesso causa dano")
		if st != null:
			worm = run.spawn_enemy("minhoca_kaizen", st.global_position, 1.0)
	elif f == 143 and st != null:
		_check(WorldLayout.in_safe(worm.global_position), "Minhoca atravessa a bolha de ar")
		worm.despawn()
		# Broto que nota o jogador pode se enterrar e virar Minhoca
		var db: EnemyData = GameData.enemies["broto_voraz"]
		db.parametro_c = 1.0
		run.player.global_position = Vector2(1500, 1300)
		broto = run.spawn_enemy("broto_voraz", Vector2(1500, 1300) + Vector2(200, 0), 1.0)
	elif f == 147:
		var db2: EnemyData = GameData.enemies["broto_voraz"]
		db2.parametro_c = 0.33
		_check(broto.burrowed, "Broto que notou o jogador se enterra")
		var hpb: float = broto.hp
		broto.take_damage(50.0)
		_check(broto.hp == hpb, "Broto enterrado não leva dano")
		broto.burrow_t = 0.05
		before_n = run.count_alive("minhoca_kaizen")
	elif f == 152:
		_check(not broto.alive, "Broto some ao germinar")
		_check(run.count_alive("minhoca_kaizen") == before_n + 1, "Broto germinou em Minhoca Kaizen")
		for e in run.enemies.duplicate():
			if is_instance_valid(e) and (e as Enemy).alive and not (e as Enemy).is_boss:
				(e as Enemy).despawn()
		# Parasita: cura 1/s e fortalece (atravessa bolsão)
		larva = run.spawn_enemy("larva_fertil", Vector2(1500, 1300) + Vector2(300, 0), 1.0)
		para = run.spawn_enemy("parasita_sinal", Vector2(1500, 1300) + Vector2(330, 0), 1.0)
		larva.hp = 10.0
	elif f == 200:
		_check(larva.empower_time > 0.0 and larva.can_enter_safe(), "Parasita fortalece e libera a bolha")
		_check(larva.hp > 10.0, "Parasita cura o aliado")
		larva.despawn()
		para.despawn()
		var s: Enemy = run.spawn_enemy("estrutura_raiz", Vector2(1500, 1300) + Vector2(400, 0), 1.0)
		proj_mark = run.projectiles_node.get_child_count()
		s.take_damage(1.0)
		_check(run.projectiles_node.get_child_count() == proj_mark + 1, "Estrutura de Raiz reage a dano com um projétil")
		s.take_damage(1.0)
		_check(run.projectiles_node.get_child_count() == proj_mark + 1, "reação da Estrutura tem espera (8 s)")
		s.despawn()
		# Horda: um chefe por nível, perto do jogador
		if run.boss != null and is_instance_valid(run.boss):
			run.boss.despawn()
		run.boss = null
		run.boss_active = false
		_check(run.fun != null and run.fun.mode == "horde", "modo Horda ativo")
		run.fun.on_level_up(1)
	elif f == 206:
		_check(run.boss_active and run.boss != null, "subir de nível invoca um chefe (Horda)")
		if run.boss != null:
			_check(run.boss.global_position.distance_to(run.player.global_position) < 500.0, "chefe nasce perto do jogador")
			run.boss.die()
	elif f == 212:
		_check(not run.fun.finished, "chefe de nível derrotado não encerra o modo")
	elif f == 220:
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
