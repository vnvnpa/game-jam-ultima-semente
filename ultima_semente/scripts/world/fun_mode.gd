class_name FunMode
extends Node
## Regras dos modos de DIVERSÃO (fora da história): Infinito, Horda, Engrenagens e Chefes.
## Fica em World/FunMode de scenes/world/fun_*_run.tscn e é consultado pelo Run.
## Nada aqui concede Núcleos nem altera a campanha: só recordes próprios
## (SaveManager.record_fun_run). Todos os números são ajustáveis no Inspector.

const MODE_NAMES: Dictionary = {
	"infinite": "Infinito",
	"horde": "Horda",
	"gears": "Engrenagens",
	"bosses": "Chefes",
}

@export_enum("infinite", "horde", "gears", "bosses") var mode: String = "infinite"
@export_group("Infinito")
## A cada tantos segundos aparece um aviso de marco (a pressão sobe sozinha pelo perfil de ondas).
@export var milestone_every: float = 300.0
@export_group("Horda")
## Segundos que é preciso sobreviver para vencer.
@export var horde_target_time: float = 600.0
@export_group("Chefes")
## ids (data/enemies) dos chefes, em ordem.
@export var boss_sequence: Array = ["guardiao_raizes", "jardineiro_vazio", "coracao_rede"]
@export var boss_first_delay: float = 4.0
## Segundos entre a queda de um chefe e o despertar do próximo.
@export var boss_intermission: float = 12.0
## Fração da vida máxima recuperada ao derrotar um chefe.
@export var boss_heal_fraction: float = 0.5
@export var boss_biomass_reward: int = 40
@export_group("Chefe por nível (Infinito e Horda)")
## A cada nível do jogador um chefe é invocado perto dele (um por vez; níveis ganhos com um chefe vivo
## ficam na fila, no máximo 1). Derrotá-lo rende Biomassa, sem cura e sem encerrar o modo.
@export var level_bosses: bool = true
@export var level_boss_ids: Array = ["guardiao_raizes", "jardineiro_vazio"]
@export var level_boss_dist_min: float = 330.0
@export var level_boss_dist_max: float = 430.0
@export_group("")

var run: Run = null
var boss_index: int = 0
var wait_t: float = 0.0
var end_t: float = -1.0
var finished: bool = false
var _milestone: int = 0
var level_boss_pending: int = 0


func setup(r: Run) -> void:
	run = r
	wait_t = boss_first_delay
	# Só o Infinito mantém a nave de extração (encerrar com a pontuação).
	if mode != "infinite":
		for it in run.interactables.duplicate():
			var i: Interactable = it
			if i.kind == "ship":
				run.interactables.erase(i)
				i.visible = false
	if mode == "bosses":
		# Só chefes: sem ondas nem eventos de ameaça.
		run.director.process_mode = Node.PROCESS_MODE_DISABLED
		run.events.enabled = false


func mode_name() -> String:
	return str(MODE_NAMES.get(mode, "Diversão"))


## Chamado pelo Run a cada quadro de física.
func tick(delta: float) -> void:
	if run == null or run.ended:
		return
	if end_t > 0.0:
		end_t -= delta
		if end_t <= 0.0:
			run.end_run("fun_clear")
		return
	_tick_level_bosses()
	match mode:
		"infinite":
			_tick_infinite()
		"horde":
			if run.state.run_time >= horde_target_time:
				_finish("Horda vencida! Você sobreviveu.", 1.5)
		"gears":
			if run.objectives != null and run.objectives.activated_count() >= run.objectives.required:
				_finish("Todas as engrenagens ativadas!", 1.5)
		"bosses":
			_tick_bosses(delta)


func _finish(text: String, delay: float) -> void:
	if finished:
		return
	finished = true
	end_t = delay
	run.notify(text, UIKit.COL_GOOD, "victory")
	run.director.process_mode = Node.PROCESS_MODE_DISABLED


func _tick_infinite() -> void:
	var m: int = int(run.state.run_time / maxf(milestone_every, 1.0))
	if m > _milestone:
		_milestone = m
		run.notify("%s sobrevividos! A pressão não para de crescer." % GameManager.format_time(float(m) * milestone_every), UIKit.COL_WARN, "alert")


func _boss_alive() -> bool:
	return run.boss != null and is_instance_valid(run.boss) and run.boss.alive


func _tick_bosses(delta: float) -> void:
	if boss_index >= boss_sequence.size() or _boss_alive():
		return
	wait_t -= delta
	var arena: BossArena = WorldLayout.boss_arena
	if wait_t > 0.0 or arena == null or run.player == null:
		return
	if run.player.global_position.distance_to(arena.global_position) < arena.trigger_radius:
		if not run.spawn_boss(str(boss_sequence[boss_index])):
			push_error("FunMode: chefe '%s' não pôde ser criado." % str(boss_sequence[boss_index]))
			boss_index += 1


## Chamado pelo Run quando um chefe cai (no lugar da recompensa da história).
func _level_boss_mode() -> bool:
	return level_bosses and (mode == "infinite" or mode == "horde") and not level_boss_ids.is_empty()


## Chamado pelo Run a cada nível ganho.
func on_level_up(gained: int) -> void:
	if not _level_boss_mode() or finished or gained <= 0:
		return
	level_boss_pending = mini(level_boss_pending + gained, 1)


func _tick_level_bosses() -> void:
	if level_boss_pending <= 0 or not _level_boss_mode() or finished:
		return
	if _boss_alive() or run.boss_active or run.player == null or run.player.dead:
		return
	var id: String = str(level_boss_ids[randi() % level_boss_ids.size()])
	var data: EnemyData = GameData.enemies.get(id)
	if data == null:
		level_boss_pending = 0
		return
	for i in 16:
		var pos: Vector2 = run.player.global_position + Vector2.from_angle(randf() * TAU) * randf_range(level_boss_dist_min, level_boss_dist_max)
		if run.is_free_spot(pos, data.raio + 10.0):
			if run.spawn_boss_at(id, pos):
				level_boss_pending -= 1
			return


func on_boss_killed(_dead: Enemy) -> void:
	if _level_boss_mode():
		run.state.add_biomass(boss_biomass_reward)
		run.float_text(run.player.global_position + Vector2(0, -34), "+%d Biomassa" % boss_biomass_reward, UIKit.COL_BIO)
		return
	boss_index += 1
	run.player.heal(run.state.max_hp() * boss_heal_fraction, false)
	run.oxygen.add_percent(1.0)
	run.state.add_biomass(boss_biomass_reward)
	run.float_text(run.player.global_position + Vector2(0, -34), "+%d Biomassa" % boss_biomass_reward, UIKit.COL_BIO)
	if boss_index >= boss_sequence.size():
		_finish("Todos os chefes foram derrotados!", 3.0)
		return
	wait_t = boss_intermission
	var nxt: EnemyData = GameData.enemies.get(str(boss_sequence[boss_index]))
	run.notify("Vida recuperada. Próximo: %s. Reponha no posto e volte à arena." % (nxt.nome if nxt != null else "chefe"), UIKit.COL_NUC, "")


func score(cleared: bool) -> int:
	var t: int = int(run.state.run_time)
	var kills: int = run.state.kills
	match mode:
		"infinite":
			return kills * 10 + t * 2 + (run.state.level - 1) * 25
		"horde":
			return kills * 10 + t + (1000 if cleared else 0)
		"gears":
			var n: int = run.objectives.activated_count() if run.objectives != null else 0
			return n * 150 + kills * 5 + (maxi(0, 1200 - t) * 2 if cleared else 0)
		"bosses":
			return boss_index * 800 + kills * 5 + (maxi(0, 1500 - t) * 2 if cleared else 0)
	return kills * 10


## Dados extras do resumo da partida (usados pela tela de resultado e pelo save).
func build_summary(reason: String) -> Dictionary:
	var cleared: bool = reason == "fun_clear"
	var d: Dictionary = {"game_mode": mode, "mode_label": mode_name(), "cleared": cleared, "score": score(cleared)}
	match mode:
		"horde":
			d["target_time"] = horde_target_time
		"gears":
			d["part"] = run.objectives.activated_count() if run.objectives != null else 0
			d["part_total"] = run.objectives.required if run.objectives != null else 0
		"bosses":
			d["part"] = boss_index
			d["part_total"] = boss_sequence.size()
	return d


func objective_text() -> String:
	match mode:
		"infinite":
			return "Sobreviva o máximo que puder. Pontos: %d" % score(false)
		"horde":
			var left: float = maxf(0.0, horde_target_time - run.state.run_time)
			return "Sobreviva à horda: faltam %s  •  Criaturas: %d" % [GameManager.format_time(left), run.state.kills]
		"gears":
			if run.objectives == null:
				return ""
			if run.objectives.active != null:
				return run.objectives.objective_text()
			return "Ative as engrenagens (%d/%d). Escolha uma e resista às ondas." % [run.objectives.activated_count(), run.objectives.required]
		"bosses":
			if boss_index >= boss_sequence.size():
				return "Todos os chefes derrotados!"
			var cur: EnemyData = GameData.enemies.get(str(boss_sequence[boss_index]))
			var nm: String = cur.nome if cur != null else "chefe"
			if _boss_alive():
				return "Chefe %d/%d: derrote %s." % [boss_index + 1, boss_sequence.size(), nm]
			if boss_index > 0 and wait_t > 0.0:
				return "Próximo chefe (%s) em %ds. Reponha no posto." % [nm, ceili(wait_t)]
			return "Entre na arena: %s (%d/%d) desperta ao se aproximar." % [nm, boss_index + 1, boss_sequence.size()]
	return ""
