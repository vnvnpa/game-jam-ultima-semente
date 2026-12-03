class_name SpawnDirector
extends Node
## Controla o surgimento de inimigos em mapa aberto (GDD 8): etapa por tempo,
## limite de ativos, tipos permitidos, posições válidas longe do jogador,
## elites e dificuldade com teto (não cresce sem limite).
## TODOS os números vêm de um WaveProfile (data/waves/*.tres, escolhido por
## `profile_id`): edite o .tres no Inspector para balancear.

const INVALID_POS: Vector2 = Vector2(-9999.0, -9999.0)

var run: Run = null
var profile: WaveProfile = null
var timer: float = 1.0
var elites_spawned: int = 0
var next_elite_time: float = 390.0
var event_boost: int = 0
## Contagem para o próximo bando enviado atrás de quem se esconde no bolsão de ar.
var pocket_t: float = 0.0
var para_t: float = 0.0
## id do WaveProfile usado por esta fase (ex.: "floresta", "jardim").
@export var profile_id: String = "floresta"
## Fases dedicadas começam como se já tivessem passado `time_offset` segundos
## (etapa, teto de inimigos e vida inimiga usam o tempo + deslocamento).
@export var time_offset: float = 0.0
## Segundo de expedição em que a primeira elite surge.
@export var first_elite_time: float = 390.0


func setup(r: Run) -> void:
	run = r
	profile = GameData.wave_profiles.get(profile_id)
	if profile == null:
		push_error("SpawnDirector: perfil '%s' não encontrado." % profile_id)
		profile = WaveProfile.new()
	next_elite_time = first_elite_time - run.state.stat("elite_time_shift")
	pocket_t = profile.bolsao_intervalo
	para_t = profile.parasita_bolsao_intervalo


func _t() -> float:
	return run.state.run_time + time_offset


func min_distance() -> float:
	return profile.dist_min if profile != null else 250.0


## Etapa vigente no tempo t (a última cujo `inicio` já passou).
func _stage(t: float) -> WaveStage:
	var best: WaveStage = null
	if profile == null:
		return null
	for s in profile.stages:
		var st: WaveStage = s
		if t >= st.inicio and (best == null or st.inicio >= best.inicio):
			best = st
	return best


func stage_name_at(t: float) -> String:
	var st: WaveStage = _stage(t)
	return st.nome if st != null else ""


func _progress(t: float) -> float:
	return clampf(t / maxf(profile.tempo_rampa, 1.0), 0.0, 1.0)


func current_cap(t: float) -> int:
	var cap: int = roundi(lerpf(profile.cap_inicio, profile.cap_fim, _progress(t))) + event_boost
	if run.boss_active:
		cap = roundi(float(cap) * profile.chefe_mult_limite)
	cap = roundi(float(cap) * Quality.cap_mult)
	return maxi(6, mini(cap, hard_limit()))


## Teto absoluto de inimigos comuns (perfil de ondas × qualidade gráfica).
func hard_limit() -> int:
	return maxi(6, roundi(float(profile.limite_maximo) * Quality.cap_mult))


func current_interval(t: float) -> float:
	var iv: float = lerpf(profile.intervalo_inicio, profile.intervalo_fim, _progress(t))
	if run != null and run.boss_active:
		iv *= profile.chefe_mult_intervalo
	return iv


## Lista de [id, peso] permitidos no tempo t.
func weights(t: float) -> Array:
	var out: Array = []
	var st: WaveStage = _stage(t)
	if st == null:
		return out
	for id in st.pesos:
		out.append([str(id), int(st.pesos[id])])
	return out


func pick_type(t: float) -> String:
	var list: Array = weights(t)
	var total: int = 0
	for w in list:
		total += int(w[1])
	var roll: int = randi() % maxi(total, 1)
	for w in list:
		roll -= int(w[1])
		if roll < 0:
			return str(w[0])
	return "larva_fertil"


## Escalonamento leve de vida por etapa (dano e velocidade NÃO escalam).
func hp_scale(t: float) -> float:
	return 1.0 + profile.escala_vida_max * _progress(t)


func max_elites(t: float) -> int:
	var st: WaveStage = _stage(t)
	return st.max_elites if st != null else 1


func find_spawn_pos(radius: float, dmin: float = -1.0, dmax: float = -1.0) -> Vector2:
	var lo: float = dmin if dmin >= 0.0 else profile.dist_min
	var hi: float = dmax if dmax >= 0.0 else profile.dist_max
	var center: Vector2 = run.player.global_position
	for i in 16:
		var pos: Vector2 = center + Vector2.from_angle(randf() * TAU) * randf_range(lo, hi)
		if run.is_spawn_valid(pos, radius):
			return pos
	return INVALID_POS


## `room` limita quantos inimigos o conjunto pode criar (bandos contam por inimigo).
func spawn_group(count: int, dmin: float, dmax: float, room: int = 9999) -> int:
	var t: float = _t()
	var made: int = 0
	for i in count:
		var free: int = mini(hard_limit() - run.regular_enemy_count(), room - made)
		if free <= 0:
			break
		var id: String = pick_type(t)
		var data: EnemyData = GameData.enemies[id]
		var pos: Vector2 = find_spawn_pos(data.raio, dmin, dmax)
		if pos == INVALID_POS:
			continue
		if data.grupo_max > 1:
			var n: int = mini(randi_range(data.grupo_min, data.grupo_max), free)
			made += run.spawn_pack(id, pos, n, 46.0, hp_scale(t), false).size()
		else:
			run.spawn_enemy(id, pos, hp_scale(t))
			made += 1
	return made


## Só o Broto Voraz atravessa a bolha: quem se esconde nela recebe um bando atrás de si.
func _spawn_pocket_pack() -> void:
	var data: EnemyData = GameData.enemies.get("broto_voraz")
	if data == null:
		return
	var pos: Vector2 = find_spawn_pos(data.raio, profile.dist_min, profile.dist_min + 160.0)
	if pos == INVALID_POS:
		return
	var made: Array = run.spawn_pack("broto_voraz", pos, profile.bolsao_bando, 46.0, hp_scale(_t()), false)
	if not made.is_empty():
		run.notify("Brotos Vorazes atravessam a bolha!", UIKit.COL_WARN, "alert")


## Bolha de ar onde o jogador está ou a até `parasita_bolsao_perto` px da borda (senão null).
func _pocket_near_player() -> Station:
	var p: Vector2 = run.player.global_position
	var st: Station = WorldLayout.nearest_station(p)
	if st != null and p.distance_to(st.global_position) <= st.radius + profile.parasita_bolsao_perto:
		return st
	return null


## Um bando de Parasitas de Sinal nasce junto à bolha (do lado de fora): eles fortalecem os inimigos
## próximos, que passam a atravessar a bolha. Invocados: não rendem XP nem Biomassa (sem farm).
func _spawn_pocket_parasites(st: Station) -> void:
	var data: EnemyData = GameData.enemies.get("parasita_sinal")
	if data == null:
		return
	var room: int = profile.parasita_bolsao_max - run.count_alive("parasita_sinal")
	var n: int = mini(profile.parasita_bolsao_bando, room)
	if n <= 0 or run.regular_enemy_count() >= hard_limit():
		return
	var center: Vector2 = st.global_position + Vector2.from_angle(randf() * TAU) * (st.radius + 110.0)
	var made: Array = run.spawn_pack("parasita_sinal", center, n, 60.0, hp_scale(_t()), true)
	if not made.is_empty():
		run.notify("Parasitas de Sinal cercam a bolha de ar!", UIKit.COL_WARN, "alert")


func spawn_elite() -> bool:
	var t: float = _t()
	var data: EnemyData = GameData.enemies["anomalia"]
	var pos: Vector2 = find_spawn_pos(data.raio, profile.elite_dist_min, profile.elite_dist_max)
	if pos == INVALID_POS:
		return false
	var mods: Array = profile.elite_ids
	var mod_id: String = str(mods[randi() % mods.size()]) if not mods.is_empty() else ""
	var e: Enemy = run.spawn_enemy("anomalia", pos, hp_scale(t), mod_id)
	if e == null:
		return false
	elites_spawned += 1
	run.notify("Uma Anomalia surgiu: %s" % e.display_name(), UIKit.COL_WARN, "alert")
	return true


func elite_count() -> int:
	var n: int = 0
	for e in run.enemies:
		if is_instance_valid(e) and (e as Enemy).alive and (e as Enemy).elite:
			n += 1
	return n


func _physics_process(delta: float) -> void:
	if run == null or profile == null or run.ended or run.player == null or run.player.dead:
		return
	var t: float = _t()
	timer -= delta
	if timer <= 0.0:
		timer = current_interval(t)
		var room: int = current_cap(t) - run.regular_enemy_count()
		if room > 0:
			var st: WaveStage = _stage(t)
			var batch: int = st.lote if st != null else 1
			spawn_group(mini(batch, room), profile.dist_min, profile.dist_max, room)
	if profile.bolsao_intervalo > 0.0 and WorldLayout.in_safe(run.player.global_position):
		pocket_t -= delta
		if pocket_t <= 0.0:
			pocket_t = profile.bolsao_intervalo
			_spawn_pocket_pack()
	else:
		pocket_t = profile.bolsao_intervalo
	if profile.parasita_bolsao_intervalo > 0.0 and not run.boss_active:
		var near: Station = _pocket_near_player()
		if near != null:
			para_t -= delta
			if para_t <= 0.0:
				para_t = profile.parasita_bolsao_intervalo
				_spawn_pocket_parasites(near)
		else:
			para_t = profile.parasita_bolsao_intervalo
	var rt: float = run.state.run_time
	if rt >= next_elite_time and not run.boss_active:
		if elite_count() < max_elites(t):
			if spawn_elite():
				next_elite_time = rt + profile.elite_intervalo
			else:
				# Sem posição válida agora: tenta de novo em breve, não a cada quadro.
				next_elite_time = rt + profile.elite_nova_tentativa
		else:
			next_elite_time = rt + profile.elite_espera_cheio
