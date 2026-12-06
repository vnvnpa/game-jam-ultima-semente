@tool
class_name Enemy
extends CharacterBody2D
## Inimigo genérico guiado por EnemyData. O comportamento muda conforme
## data.comportamento. Inimigos mortos nunca atacam (alive == false).
## Inclui o Broto Voraz (que pode se enterrar e virar Minhoca Kaizen) e a própria Minhoca.

const KAIZEN_MAX: int = 4               # Minhocas (vivas + em germinação) ao mesmo tempo
const KAIZEN_MAX_GARDENER: int = 8      # ... na luta contra o Jardineiro Vazio
const KAIZEN_CHANCE_GARDENER: float = 2.0 / 3.0   # ... e a chance do Broto germinar lá (fora dela vale parametro_c, 1/3)
const GERMINATE_TIME: float = 8.0       # segundos do Broto enterrado até virar Minhoca
const KAIZEN_ABSORB: float = 0.25       # fração do melhor atributo da vítima que a Minhoca absorve
const KAIZEN_MAX_HP: float = 600.0
const KAIZEN_MAX_SPEED: float = 180.0
const KAIZEN_LUNGE_MULT: float = 2.6    # velocidade da investida de mordida
const KAIZEN_FIRST_MULT: float = 2.0    # a 1ª vítima (faminta) é presa pelo dobro do tempo
const KAIZEN_PRISON_CHANCE: float = 0.3 # depois da 1ª vítima: chance de prender em vez de investir
const FLEE_RADIUS: float = 170.0        # NPCs fogem de uma Minhoca que já atacou, dentro deste raio
const STRUCT_REACT_CD: float = 8.0      # Estrutura de Raiz: espera entre projéteis de reação

## Minhocas existentes (para os NPCs fugirem delas sem varrer todos os inimigos).
static var kaizens: Array = []

var run: Run = null
var data: EnemyData = null
var hp: float = 1.0
var max_hp: float = 1.0
var alive: bool = true
var elite: bool = false
var elite_mod: String = ""
var elite_data: EliteModifier = null
var is_boss: bool = false
var damage: float = 5.0
var speed: float = 60.0
var radius: float = 10.0
var xp_value: int = 1
var bio_min: int = 1
var bio_max: int = 3
var flank_angle: float = 0.0
var contact_cd: float = 0.0
var knock: Vector2 = Vector2.ZERO
var knock_mult: float = 1.0
var root_time: float = 0.0
var poison_time: float = 0.0
var weaken_time: float = 0.0
var weaken_mult: float = 1.0
var weaken_slow: float = 1.0
var mark_time: float = 0.0
var poison_dps: float = 0.0
var empower_time: float = 0.0
var flash: float = 0.0
var anim_t: float = 0.0
var timer_a: float = 0.0
var timer_b: float = 0.0
var mode: int = 0
var charge_dir: Vector2 = Vector2.RIGHT
var look_dir: Vector2 = Vector2.RIGHT
var slide_bias_time: float = 0.0
var slide_side: float = 1.0
var strafe_side: float = 1.0
var regen_rate: float = 0.0
var explode_on_death: bool = false
var nest_children: Array = []
var seen: bool = false
## Broto Voraz: agarrado ao jogador (prende o movimento) e espera para agarrar de novo.
var latched: bool = false
var latch_t: float = 0.0
var latch_cd: float = 0.0
var latch_off: Vector2 = Vector2.ZERO
## Segundos desde o último dano sofrido (Ninho cura 1/s depois de 5 s sem dano).
var since_hit: float = 99.0
var struct_cd: float = 0.0
## Broto Voraz: ao notar o jogador, pode se enterrar e virar Minhoca Kaizen.
var noticed: bool = false
var burrowed: bool = false
var burrow_t: float = 0.0
## Fuga de NPCs perto de uma Minhoca.
var flee_t: float = 0.0
var flee_vec: Vector2 = Vector2.ZERO
## Minhoca Kaizen (mode: 0 procura, 1 prisão, 2 investida, 3 recuo).
var victim: Node2D = null
var victims: int = 0
var bites_left: int = 0
var lunge_left: int = 0
var bit_this_lunge: bool = false
var retreat_from: Vector2 = Vector2.ZERO
var attach_off: Vector2 = Vector2.ZERO
var atk_cd: float = 0.0

@export var draw_placeholder: bool = true
## Para inimigos colocados direto no mapa (ex.: ninhos): dados usados ao iniciar a expedição.
@export var preset_data: EnemyData

@onready var shape_node: CollisionShape2D = $Shape
@onready var sprite: AnimatedSprite2D = get_node_or_null("Sprite") as AnimatedSprite2D
@onready var shadow: Sprite2D = get_node_or_null("Shadow") as Sprite2D
@onready var aura: AnimatedSprite2D = get_node_or_null("Aura") as AnimatedSprite2D
var _redraw_tick: int = 0
var event_anim: StringName = &""
var event_t: float = 0.0
var _cur: StringName = &""


func _ready() -> void:
	if preset_data != null and data == null:
		radius = preset_data.raio
		_apply_frames()
		if not Engine.is_editor_hint():
			add_to_group("preplaced_enemies")
		queue_redraw()


func _dd() -> EnemyData:
	return data if data != null else preset_data


func setup(r: Run, d: EnemyData, hp_mult: float, modifier: String) -> void:
	run = r
	data = d
	radius = d.raio
	max_hp = d.vida_maxima * hp_mult
	damage = d.dano
	speed = d.velocidade
	xp_value = d.experiencia
	bio_min = d.biomassa_minima
	bio_max = d.biomassa_maxima
	flank_angle = randf() * TAU
	timer_a = randf_range(0.3, 1.5)
	strafe_side = 1.0 if randf() < 0.5 else -1.0
	elite_mod = modifier
	elite = (d.id == "anomalia")
	if elite:
		var em: EliteModifier = GameData.elite_modifiers.get(modifier)
		if em != null:
			elite_data = em
			max_hp *= em.hp_mult
			speed *= em.speed_mult
			knock_mult = em.knock_mult
			explode_on_death = em.explode_on_death
			regen_rate = max_hp * em.regen_pct
	if d.comportamento == "tanque":
		knock_mult = 0.25
	if d.comportamento == "ninho" or d.comportamento == "estrutura":
		knock_mult = 0.0
	if d.comportamento == "minhoca":
		kaizens.append(self)
	hp = max_hp
	# O CircleShape2D da cena é "local to scene": cada inimigo tem o seu.
	var circle: CircleShape2D = shape_node.shape as CircleShape2D
	if circle != null:
		circle.radius = maxf(4.0, radius * 0.8)
	_apply_frames()


## Liga o sprite (folha de animação do EnemyData) ao tamanho e ao raio do inimigo.
func _apply_frames() -> void:
	var d: EnemyData = _dd()
	if sprite == null or d == null or d.frames == null:
		return
	sprite.sprite_frames = d.frames
	var first: StringName = &"idle"
	if not d.frames.has_animation(first):
		var names: PackedStringArray = d.frames.get_animation_names()
		if names.is_empty():
			return
		first = StringName(names[0])
	var tex: Texture2D = d.frames.get_frame_texture(first, 0)
	var fw: float = float(tex.get_width())
	var fh: float = float(tex.get_height())
	var k: float = maxf(0.5, radius / (0.3 * fw))
	sprite.scale = Vector2(k, k)
	sprite.position = Vector2(0.0, radius * 0.8 - 0.4 * fh * k)
	_cur = first
	sprite.play(first)
	if shadow != null:
		var sk: float = radius * 2.0 / 28.0
		shadow.scale = Vector2(sk, sk)
		shadow.position = Vector2(0.0, radius * 0.75)
	if aura != null:
		aura.visible = elite and elite_mod != "" and aura.sprite_frames != null and aura.sprite_frames.has_animation(StringName(elite_mod))
		if aura.visible:
			var ak: float = (radius + 6.0) / 20.0
			aura.scale = Vector2(ak, ak)
			aura.position = Vector2(0.0, -2.0)
			aura.play(StringName(elite_mod))


## Toca uma animação de ação (tiro, esporos, invocação...) por `dur` segundos.
func play_event(anim: StringName, dur: float) -> void:
	if sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(anim):
		return
	event_anim = anim
	event_t = dur
	_cur = anim
	sprite.play(anim)


## Animação de base (sem evento); subclasses podem sobrescrever.
func _base_anim() -> StringName:
	var fr: SpriteFrames = sprite.sprite_frames
	if (latched or _k_biting()) and fr.has_animation(&"latch"):
		return &"latch"
	if data != null and data.comportamento == "veloz":
		var names: Array = [&"walk", &"windup", &"charge", &"recover"]
		var nm: StringName = names[clampi(mode, 0, 3)]
		if fr.has_animation(nm):
			return nm
	var moving: bool = velocity.length() > 5.0
	var order: Array = [&"walk", &"float", &"idle"] if moving else [&"idle", &"float", &"walk"]
	for a in order:
		if fr.has_animation(a):
			return a
	return _cur


## Só visual: escolhe a animação, espelha e tinge o sprite.
func _process(delta: float) -> void:
	if sprite == null or sprite.sprite_frames == null or run == null or not alive:
		return
	event_t = maxf(0.0, event_t - delta)
	var want: StringName = event_anim if event_t > 0.0 else _base_anim()
	if event_t <= 0.0 and flash > 0.6 and not is_boss and sprite.sprite_frames.has_animation(&"hurt"):
		want = &"hurt"
	if want != _cur and sprite.sprite_frames.has_animation(want):
		_cur = want
		sprite.play(want)
	if run.player != null:
		sprite.flip_h = run.player.global_position.x < global_position.x
	var f: float = 1.0 + flash * 0.8
	var c: Color = Color(f, f, f, 1.0)
	if empower_time > 0.0:
		c = Color(0.75 * f, f, f, 1.0)
	elif root_time > 0.0:
		c = Color(0.7 * f, f, 0.6 * f, 1.0)
	elif poison_time > 0.0:
		c = Color(0.8 * f, f, 0.7 * f, 1.0)
	sprite.modulate = c


## Cópia só visual do sprite para tocar a morte depois que o inimigo some.
func _spawn_death_visual() -> void:
	if sprite == null or sprite.sprite_frames == null or run == null or not sprite.sprite_frames.has_animation(&"death"):
		return
	if run.enemies_node.get_child_count() > 160:
		return
	# O corpo morto entra na mesma ordenação em Y dos inimigos (e não no nó de efeitos).
	var holder: Node2D = Node2D.new()
	run.enemies_node.add_child(holder)
	holder.global_position = global_position
	var v: AnimatedSprite2D = AnimatedSprite2D.new()
	v.sprite_frames = sprite.sprite_frames
	v.scale = sprite.scale
	v.flip_h = sprite.flip_h
	v.position = sprite.position
	holder.add_child(v)
	v.play(&"death")
	v.animation_finished.connect(holder.queue_free)


func display_name() -> String:
	if elite and elite_mod != "":
		return "Anomalia %s" % (elite_data.nome if elite_data != null else elite_mod.capitalize())
	return data.nome


# ------------------------------------------------------------- dano
func take_damage(amount: float, _tag: String = "") -> void:
	if not alive or run == null or burrowed:
		return
	var mult: float = run.state.stat("elite_dmg_mult") if (elite or is_boss) else run.state.stat("common_dmg_mult")
	var final_dmg: float = amount * mult
	if weaken_time > 0.0:
		final_dmg *= weaken_mult
	if is_boss and run.boss_immune_time > 0.0:
		final_dmg = 0.0
	hp -= final_dmg
	since_hit = 0.0
	flash = 1.0
	if final_dmg > 0.0:
		run.float_text(global_position + Vector2(0.0, -radius - 8.0), str(maxi(1, roundi(final_dmg))), Color(1.0, 0.95, 0.6))
		AudioManager.play_sfx("hit", randf_range(0.9, 1.2), -7.0)
	if hp > 0.0 and final_dmg > 0.0 and data != null and data.comportamento == "estrutura":
		_structure_react()
	if hp <= 0.0:
		die()


func _apply_dot(amount: float) -> void:
	if not alive:
		return
	hp -= amount
	flash = maxf(flash, 0.3)
	if hp <= 0.0:
		die()


func die() -> void:
	if not alive:
		return
	alive = false
	hp = 0.0
	collision_layer = 0
	if latched:
		_release_latch(run.player if run != null else null)
	_spawn_death_visual()
	visible = false
	set_physics_process(false)
	run.on_enemy_killed(self)
	run.mark_dead(self)


## Remove o inimigo em silêncio (sem XP, Biomassa nem morte): usado quando
## ele ficou preso longe do jogador e só ocupava o limite de inimigos.
func despawn() -> void:
	if not alive:
		return
	alive = false
	collision_layer = 0
	if latched:
		_release_latch(run.player if run != null else null)
	visible = false
	set_physics_process(false)
	run.mark_dead(self)


## Morte sem XP, Biomassa nem abate (vítima de Minhoca).
func kill_silent() -> void:
	if not alive:
		return
	alive = false
	hp = 0.0
	collision_layer = 0
	if latched:
		_release_latch(run.player if run != null else null)
	_spawn_death_visual()
	visible = false
	set_physics_process(false)
	run.mark_dead(self)


## Dano de outra criatura (Minhoca): sem multiplicadores do jogador e sem recompensa.
## Se matar, o atacante absorve parte dos atributos da vítima.
func take_raw_damage(amount: float, killer: Enemy) -> void:
	if not alive or run == null or burrowed or is_boss:
		return
	hp -= amount
	since_hit = 0.0
	flash = 1.0
	if hp <= 0.0:
		kill_silent()
		if killer != null and is_instance_valid(killer) and killer.alive:
			killer.absorb(self)


func apply_knockback(v: Vector2) -> void:
	knock += v * knock_mult
	if knock.length() > 650.0:
		knock = knock.normalized() * 650.0


## Enfraquecimento (Nuvem de Esporos / sinergia do Pulso): mais dano recebido e,
## se `slow` < 1, movimento mais lento.
func apply_weaken(sec: float, dmg_mult: float, slow: float) -> void:
	if weaken_time <= 0.0:
		weaken_mult = dmg_mult
		weaken_slow = slow
	else:
		weaken_mult = maxf(weaken_mult, dmg_mult)
		weaken_slow = minf(weaken_slow, slow)
	weaken_time = maxf(weaken_time, sec)


func apply_poison(dps: float, dur: float) -> void:
	poison_dps = maxf(poison_dps, dps)
	poison_time = maxf(poison_time, dur)


func apply_root(sec: float) -> void:
	if is_boss or data.comportamento == "ninho":
		return
	root_time = maxf(root_time, sec)


# ------------------------------------------------------------- loop
func _physics_process(delta: float) -> void:
	if not alive or run == null or run.ended:
		return
	anim_t += delta
	contact_cd = maxf(0.0, contact_cd - delta)
	flash = maxf(0.0, flash - delta * 5.0)
	empower_time = maxf(0.0, empower_time - delta)
	weaken_time = maxf(0.0, weaken_time - delta)
	mark_time = maxf(0.0, mark_time - delta)
	slide_bias_time = maxf(0.0, slide_bias_time - delta)
	if regen_rate > 0.0:
		hp = minf(max_hp, hp + regen_rate * delta)
	if poison_time > 0.0:
		poison_time -= delta
		_apply_dot(poison_dps * delta)
		if not alive:
			return
	since_hit += delta
	if data.comportamento == "ninho" and since_hit > 5.0 and hp < max_hp:
		hp = minf(max_hp, hp + delta)   # passivo do Ninho: 1 de vida por segundo
	if burrowed:
		_tick_burrow(delta)
		return
	var target: Vector2 = run.get_enemy_target_pos(global_position)
	var to_t: Vector2 = target - global_position
	var dist: float = to_t.length()
	var dir: Vector2 = Vector2.ZERO
	if dist > 0.001:
		dir = to_t / dist
	var move: Vector2 = Vector2.ZERO
	if root_time > 0.0:
		root_time -= delta
	else:
		flee_t -= delta
		if flee_t <= 0.0:
			flee_t = 0.25
			flee_vec = _compute_flee()
		if flee_vec != Vector2.ZERO:
			move = flee_vec * speed * 1.15   # foge de uma Minhoca que já atacou
		else:
			move = _behavior(delta, dir, dist, target)
		if move.length() > 1.0:
			look_dir = move.normalized()
	if weaken_time > 0.0 and not is_boss:
		move *= weaken_slow
	knock = knock.move_toward(Vector2.ZERO, 1100.0 * delta)
	velocity = move + knock
	move_and_slide()
	if get_slide_collision_count() > 0 and move.length() > 1.0 and slide_bias_time <= 0.0:
		slide_bias_time = 0.6
		slide_side = 1.0 if randf() < 0.5 else -1.0
		flank_angle += PI * 0.5
	if not is_boss and not can_enter_safe():
		var push: Vector2 = WorldLayout.safe_push(global_position)
		if push != Vector2.ZERO:
			global_position += push
	_try_contact()
	_redraw_tick += 1
	if _redraw_tick >= Quality.redraw_every:
		_redraw_tick = 0
		if run.player == null or global_position.distance_squared_to(run.player.global_position) < Quality.VIEW_DIST_SQ:
			queue_redraw()


## Atravessam as bolhas de ar: Broto Voraz e Minhoca Kaizen (entra_em_bolsao) e qualquer
## inimigo fortalecido por um Parasita de Sinal (empower_time > 0).
func can_enter_safe() -> bool:
	var d: EnemyData = _dd()
	return d != null and (d.entra_em_bolsao or empower_time > 0.0)


func _steer(d: Vector2) -> Vector2:
	if slide_bias_time > 0.0:
		return d.rotated(slide_side * 0.9)
	return d


func _has_contact() -> bool:
	var c: String = data.comportamento
	return c != "distancia" and c != "ninho" and c != "estrutura" and c != "broto" and c != "minhoca"


func _try_contact() -> void:
	if not _has_contact() or contact_cd > 0.0:
		return
	var pl: Player = run.player
	if pl == null or pl.dead:
		return
	var rr: float = radius + Player.RADIUS
	if global_position.distance_squared_to(pl.global_position) <= rr * rr:
		var dmg: float = damage * (1.08 if empower_time > 0.0 else 1.0)
		pl.take_damage(dmg, global_position)
		contact_cd = maxf(0.5, data.intervalo_ataque)


func _behavior(delta: float, dir: Vector2, dist: float, target: Vector2) -> Vector2:
	var c: String = data.comportamento
	if c == "veloz":
		return _b_charger(delta, dir, dist, target)
	if c == "distancia":
		return _b_ranged(delta, dir, dist)
	if c == "esporideo":
		return _b_spore(delta, dir, dist)
	if c == "parasita":
		return _b_parasite(delta, dir, dist)
	if c == "ninho":
		return _b_nest(delta)
	if c == "estrutura":
		return _b_structure(delta)
	if c == "broto":
		return _b_broto(delta, dir, dist, target)
	if c == "minhoca":
		return _b_minhoca(delta)
	if c == "tanque":
		return _steer(dir) * speed
	return _b_chase(dir, dist, target)


## Broto Voraz: corre em bando; ao tocar o jogador, agarra e o prende por `parametro_a` s
## (dano contínuo `dano`/s). Morrer, a Ruptura (Q) ou o tempo acabar o soltam; depois de soltar,
## espera `intervalo_ataque` s para agarrar de novo.
func _b_broto(delta: float, dir: Vector2, dist: float, target: Vector2) -> Vector2:
	var pl: Player = run.player
	if latched:
		if pl == null or pl.dead or latch_t <= 0.0 or not pl.is_latched():
			_release_latch(pl)
			return Vector2.ZERO
		latch_t -= delta
		global_position = pl.global_position + latch_off
		pl.take_dot(damage * delta)
		return Vector2.ZERO
	if not noticed and data.parametro_b > 0.0 and dist <= data.parametro_b:
		noticed = true
		if randf() < _burrow_chance() and _kaizen_slot_free():
			_start_burrow()
			return Vector2.ZERO
	latch_cd = maxf(0.0, latch_cd - delta)
	if pl != null and not pl.dead and latch_cd <= 0.0:
		var reach: float = radius + Player.RADIUS + 2.0
		if global_position.distance_squared_to(pl.global_position) <= reach * reach:
			var hold: float = pl.latch_attach(data.parametro_a, true)
			if hold > 0.0:
				latched = true
				latch_t = hold
				latch_off = Vector2.from_angle(randf() * TAU) * (Player.RADIUS * 0.7)
				return Vector2.ZERO
			latch_cd = 0.4
	return _b_chase(dir, dist, target)


func _release_latch(pl: Player) -> void:
	if not latched:
		return
	latched = false
	latch_cd = data.intervalo_ataque
	if pl != null:
		pl.latch_detach()
		var away: Vector2 = global_position - pl.global_position
		if away.length() < 0.5:
			away = Vector2.from_angle(randf() * TAU)
		apply_knockback(away.normalized() * 260.0)


func _b_chase(dir: Vector2, dist: float, target: Vector2) -> Vector2:
	var tp: Vector2 = target
	if dist > 110.0 and run.player != null and target.is_equal_approx(run.player.global_position):
		tp = run.lead_point(global_position, speed, 0.7)   # intercepta em vez de seguir o rastro
	var goal: Vector2 = tp + Vector2.from_angle(flank_angle) * clampf(dist * 0.35, 0.0, 80.0)
	var d: Vector2 = goal - global_position
	if dist < 60.0 or d.length() < 1.0:
		d = dir
	else:
		d = d.normalized()
	return _steer(d) * speed


func _b_charger(delta: float, dir: Vector2, dist: float, target: Vector2) -> Vector2:
	if mode == 0:
		timer_a -= delta
		if timer_a <= 0.0 and dist < 340.0 and dist > 80.0:
			mode = 1
			timer_b = 0.4
		return _steer(dir) * speed * 0.9
	if mode == 1:
		timer_b -= delta
		flash = maxf(flash, 0.55)
		if timer_b <= 0.0:
			mode = 2
			timer_b = 0.45
			charge_dir = (_aim_point(data.parametro_a) - global_position).normalized()   # investe onde o Kael vai estar
		return Vector2.ZERO
	if mode == 2:
		timer_b -= delta
		if timer_b <= 0.0:
			mode = 3
			timer_b = 0.7
		return charge_dir * data.parametro_a
	timer_b -= delta
	if timer_b <= 0.0:
		mode = 0
		timer_a = data.parametro_b + randf() * 0.8
	return Vector2.ZERO


func _b_ranged(delta: float, dir: Vector2, dist: float) -> Vector2:
	var pref: float = data.alcance_preferido
	var m: Vector2 = Vector2.ZERO
	if dist > pref + 40.0:
		m = dir
	elif dist < pref - 70.0:
		m = -dir
	else:
		m = dir.orthogonal() * strafe_side * 0.5
	timer_b -= delta
	if timer_b <= 0.0:
		timer_b = randf_range(1.4, 3.0)
		strafe_side = -strafe_side   # troca o lado do giro: fica imprevisível
	timer_a -= delta
	if timer_a <= 0.0 and dist < pref + 140.0:
		timer_a = data.intervalo_ataque + randf() * 0.5
		_shoot(_aim_point(230.0))   # mira prevendo o movimento do Kael
	return _steer(m) * speed


## Ponto de mira com antecipação: onde o Kael estará quando um projétil de `proj_speed` chegar.
func _aim_point(proj_speed: float, lead_scale: float = 1.0) -> Vector2:
	var t: Vector2 = run.get_enemy_target_pos(global_position)
	if run.player != null and t.is_equal_approx(run.player.global_position):
		return run.lead_point(global_position, proj_speed, lead_scale)
	return t


func _shoot(at: Vector2) -> void:
	play_event(&"shoot", 0.4)
	var p: Projectile = run.new_projectile()
	p.friendly = false
	p.dir = (at - global_position).normalized()
	p.speed = 230.0
	p.damage = damage
	p.life = 2.4
	p.radius = 6.0
	p.color = Color(0.95, 0.35, 0.85)
	p.position = global_position + p.dir * (radius + 4.0)
	run.spawn_projectile(p)
	AudioManager.play_sfx("spit", randf_range(0.9, 1.1), -9.0)


## Esporídeo: rodeia o jogador (a `alcance_preferido`) deixando poças de esporos ao redor dele.
func _b_spore(delta: float, dir: Vector2, dist: float) -> Vector2:
	timer_a -= delta
	if timer_a <= 0.0:
		timer_a = data.intervalo_ataque
		play_event(&"spore", 0.4)
		var spot: Vector2 = global_position
		if dist < 420.0:
			spot = run.predict_player_pos(1.0)   # poça na rota do Kael, não aos pés do esporídeo
		run.spawn_spore_zone(spot, data.parametro_a, data.parametro_b, 6.0)
	var pref: float = data.alcance_preferido
	if pref <= 0.0:
		return _steer(dir) * speed
	var m: Vector2 = Vector2.ZERO
	if dist > pref + 40.0:
		m = dir
	elif dist < pref - 40.0:
		m = -dir * 0.6
	else:
		m = dir.orthogonal() * strafe_side
	return _steer(m) * speed


func _b_parasite(delta: float, dir: Vector2, dist: float) -> Vector2:
	timer_a -= delta
	if timer_a <= 0.0:
		timer_a = 0.5
		play_event(&"pulse", 0.5)
		var r2: float = data.parametro_a * data.parametro_a
		for e in run.enemies:
			if not is_instance_valid(e) or e == self:
				continue
			var en: Enemy = e
			if en.alive and not en.burrowed and en.global_position.distance_squared_to(global_position) <= r2:
				en.empower_time = 1.0
				if not en.is_boss:
					en.hp = minf(en.max_hp, en.hp + 0.5)
	var pref: float = data.alcance_preferido
	var m: Vector2 = Vector2.ZERO
	if dist > pref + 30.0:
		m = dir
	elif dist < pref - 50.0:
		m = -dir
	else:
		m = dir.orthogonal() * strafe_side * 0.4
	return _steer(m) * speed


## Estrutura do Coração: parada, lança raízes telegrafadas sobre o jogador.
func _b_structure(delta: float) -> Vector2:
	struct_cd = maxf(0.0, struct_cd - delta)
	timer_a -= delta
	if timer_a <= 0.0:
		timer_a = data.intervalo_ataque
		var pl: Player = run.player
		if pl != null and not pl.dead and global_position.distance_to(pl.global_position) < 700.0:
			run.spawn_root_slam(run.predict_player_pos(1.0), 52.0, data.parametro_a, 1.0)   # mira onde o Kael vai estar
	return Vector2.ZERO


func _b_nest(delta: float) -> Vector2:
	if run.player != null and global_position.distance_to(run.player.global_position) < 700.0:
		seen = true
	timer_a -= delta
	if timer_a <= 0.0:
		timer_a = data.intervalo_ataque
		var pl: Player = run.player
		if pl != null and global_position.distance_to(pl.global_position) < 900.0:
			var alive_children: Array = []
			for c in nest_children:
				if is_instance_valid(c) and (c as Enemy).alive:
					alive_children.append(c)
			nest_children = alive_children
			if nest_children.size() < 4:
				var pos: Vector2 = global_position + Vector2.from_angle(randf() * TAU) * (radius + 22.0)
				if run.is_free_spot(pos, 12.0):
					play_event(&"spawn", 0.5)
					var child: Enemy = run.spawn_enemy("larva_fertil", pos, 1.0)
					if child != null:
						nest_children.append(child)
	return Vector2.ZERO


# ------------------------------------------------ Estrutura de Raiz
## Quando atacada, dispara um projétil no jogador (no máximo 1 a cada STRUCT_REACT_CD s).
func _structure_react() -> void:
	if struct_cd > 0.0:
		return
	var pl: Player = run.player
	if pl == null or pl.dead:
		return
	struct_cd = STRUCT_REACT_CD
	_shoot(_aim_point(230.0))


# ------------------------------------------------ Broto: germinação
## Na luta contra o Jardineiro Vazio: até 8 Minhocas e 2/3 de chance de germinar (inverso do normal).
func _gardener_fight() -> bool:
	for e in run.enemies:
		if is_instance_valid(e) and e is Gardener and (e as Gardener).alive:
			return true
	return false


func _kaizen_cap() -> int:
	return KAIZEN_MAX_GARDENER if _gardener_fight() else KAIZEN_MAX


func _burrow_chance() -> float:
	return KAIZEN_CHANCE_GARDENER if _gardener_fight() else data.parametro_c


func _kaizen_slot_free() -> bool:
	var n: int = 0
	for e in run.enemies:
		if not is_instance_valid(e):
			continue
		var en: Enemy = e
		if en.alive and en.data != null and (en.burrowed or en.data.comportamento == "minhoca"):
			n += 1
	return n < _kaizen_cap()


func _start_burrow() -> void:
	burrowed = true
	burrow_t = GERMINATE_TIME
	collision_layer = 0
	velocity = Vector2.ZERO
	if sprite != null:
		sprite.visible = false
	if shadow != null:
		shadow.visible = false
	queue_redraw()


func _tick_burrow(delta: float) -> void:
	burrow_t -= delta
	queue_redraw()
	if burrow_t > 0.0:
		return
	var pos: Vector2 = global_position
	var m: Enemy = run.spawn_enemy("minhoca_kaizen", pos, 1.0)
	if m != null:
		if xp_value == 0:   # Broto invocado por chefe: a Minhoca também não rende (sem farm)
			m.xp_value = 0
			m.bio_min = 0
			m.bio_max = 0
		run.fx_burst(pos, Color(0.45, 0.3, 0.15), 10, 30.0)
		run.fx_ring(pos, 36.0, Color(0.85, 0.47, 0.17), 0.4)
		AudioManager.play_sfx("explosion", 1.4, -10.0)
	despawn()   # o Broto some sem abate, XP nem Biomassa


func _draw_mound() -> void:
	var k: float = clampf(1.0 - burrow_t / GERMINATE_TIME, 0.0, 1.0)
	var tex: Texture2D = VineArt.tex("mound")
	if tex != null:
		# 5 estágios do buraco (40 px, centro em (20, 24)); no último o chão treme e brilha.
		var stage: int = mini(4, int(k * 5.0))
		var shake: float = (1.0 if int(anim_t * 30.0) % 2 == 0 else -1.0) if stage >= 4 else 0.0
		draw_texture_rect_region(tex, Rect2(-20.0 + shake, -24.0, 40.0, 40.0), Rect2(float(stage) * 40.0, 0.0, 40.0, 40.0))
		return
	var r: float = 9.0 + 7.0 * k
	draw_circle(Vector2.ZERO, r, Color(0.3, 0.2, 0.12, 0.95))
	draw_circle(Vector2(-2, -2), r * 0.6, Color(0.42, 0.3, 0.18, 0.95))
	for i in 5:
		var a: float = float(i) * TAU / 5.0 + 0.4
		draw_line(Vector2.from_angle(a) * r * 0.5, Vector2.from_angle(a) * (r + 4.0 * k + sin(anim_t * 6.0 + float(i))), Color(0.15, 0.1, 0.06), 2.0)
	if k > 0.7:
		draw_arc(Vector2.ZERO, r + 4.0, 0.0, TAU, 20, Color(0.9, 0.4, 0.35, 0.4 + 0.4 * sin(anim_t * 12.0)), 2.0)


# ------------------------------------------- fuga dos NPCs (Minhoca)
func _compute_flee() -> Vector2:
	if kaizens.is_empty() or latched or is_boss or data == null:
		return Vector2.ZERO
	var c: String = data.comportamento
	if c == "ninho" or c == "estrutura" or c == "minhoca":
		return Vector2.ZERO
	var v: Vector2 = Vector2.ZERO
	var keep: Array = []
	for k in kaizens:
		if not is_instance_valid(k):
			continue
		keep.append(k)
		var m: Enemy = k
		if not m.alive or m.burrowed or m.victims <= 0:
			continue
		var off: Vector2 = global_position - m.global_position
		if off.length() < FLEE_RADIUS:
			v += off.normalized()
	kaizens = keep
	return v.normalized()


# ------------------------------------------------- Minhoca Kaizen
func _k_biting() -> bool:
	return data != null and data.comportamento == "minhoca" and (mode == 1 or mode == 2)


func _b_minhoca(delta: float) -> Vector2:
	atk_cd = maxf(0.0, atk_cd - delta)
	if mode == 0:
		return _k_seek()
	if mode == 1:
		return _k_prison(delta)
	if mode == 2:
		return _k_lunge(delta)
	return _k_retreat(delta)


func _k_radius(t: Node2D) -> float:
	if t is Player:
		return Player.RADIUS
	return (t as Enemy).radius


## Alvo mais próximo dentro de `rng`: o jogador ou qualquer criatura (menos Ninho, chefes, Estruturas e outras Minhocas).
func _k_pick_target(rng: float, exclude: Node2D = null) -> Node2D:
	var best: Node2D = null
	var best_d: float = rng * rng
	var pl: Player = run.player
	if pl != null and not pl.dead and pl != exclude:
		var dp: float = global_position.distance_squared_to(pl.global_position)
		if dp < best_d:
			best_d = dp
			best = pl
	for e in run.enemies:
		if not is_instance_valid(e) or e == self or e == exclude:
			continue
		var en: Enemy = e
		if not en.alive or en.burrowed or en.is_boss or en.data == null:
			continue
		var c: String = en.data.comportamento
		if c == "ninho" or c == "minhoca" or c == "chefe" or c == "estrutura":
			continue
		var d: float = global_position.distance_squared_to(en.global_position)
		if d < best_d:
			best_d = d
			best = en
	return best


func _k_seek() -> Vector2:
	var t: Node2D = _k_pick_target(400.0)
	if t == null and run.player != null and not run.player.dead:
		t = run.player
	if t == null:
		return Vector2.ZERO
	var to: Vector2 = t.global_position - global_position
	var reach: float = radius + _k_radius(t) + 14.0
	if to.length() <= reach and atk_cd <= 0.0:
		_k_start_attack(t)
		return Vector2.ZERO
	if t == run.player and to.length() > 110.0:
		to = run.lead_point(global_position, speed, 0.7) - global_position   # corta caminho
	return _steer(to.normalized()) * speed


## 1ª vítima: prisão com o dobro do tempo (faminta). Depois: 30% prisão, 70% investida de mordida.
func _k_start_attack(t: Node2D) -> void:
	victim = t
	var hungry: bool = victims == 0
	victims += 1
	var prison: bool = hungry or randf() < KAIZEN_PRISON_CHANCE
	if prison:
		var total: float = data.parametro_a * (KAIZEN_FIRST_MULT if hungry else 1.0)
		if t is Player:
			var hold: float = (t as Player).latch_attach(total)
			if hold > 0.0:
				latched = true
				latch_t = hold
				total = minf(total, hold)
			else:
				prison = false
		else:
			var en: Enemy = t as Enemy
			en.root_time = maxf(en.root_time, total + 0.5)
		if prison:
			mode = 1
			bites_left = maxi(1, int(total))
			timer_b = 1.0
			attach_off = (global_position - t.global_position).limit_length(radius + _k_radius(t))
			return
	mode = 2
	lunge_left = 1
	bit_this_lunge = false
	timer_a = 0.3
	charge_dir = (t.global_position - global_position).normalized()


func _k_victim_ok() -> bool:
	if victim == null or not is_instance_valid(victim):
		return false
	if victim is Player:
		return not (victim as Player).dead
	return (victim as Enemy).alive


## Prisão: 1 mordida por segundo; a última deixa sangramento.
func _k_prison(delta: float) -> Vector2:
	var pl: Player = victim as Player if is_instance_valid(victim) else null
	if not _k_victim_ok() or (pl != null and not pl.is_latched()):
		_k_end_prison()
		return Vector2.ZERO
	global_position = victim.global_position + attach_off
	knock = Vector2.ZERO
	timer_b -= delta
	if timer_b <= 0.0:
		timer_b += 1.0
		bites_left -= 1
		_bite(victim, damage, bites_left <= 0)
		if bites_left <= 0:
			_k_end_prison()
	return Vector2.ZERO


func _k_end_prison() -> void:
	var pl: Player = null
	if is_instance_valid(victim) and victim is Player:
		pl = victim as Player
	if latched:
		_release_latch(pl)
	latched = false
	retreat_from = victim.global_position if is_instance_valid(victim) else global_position
	mode = 3
	timer_a = 0.7
	atk_cd = 1.2


## Investida: uma mordida em quem está perto; se achar outra vítima junto, vira e morde de novo.
func _k_lunge(delta: float) -> Vector2:
	if not _k_victim_ok():
		mode = 3
		timer_a = 0.5
		retreat_from = global_position - charge_dir * 10.0
		return Vector2.ZERO
	timer_a -= delta
	if not bit_this_lunge:
		var d: float = victim.global_position.distance_to(global_position)
		if d <= radius + _k_radius(victim) + 4.0:
			bit_this_lunge = true
			_bite(victim, damage, true)
	if timer_a <= 0.0:
		if bit_this_lunge and lunge_left > 0 and _k_victim_ok():
			var other: Node2D = _k_pick_target(130.0, victim)
			if other != null:
				victim = other
				lunge_left -= 1
				bit_this_lunge = false
				timer_a = 0.3
				charge_dir = (other.global_position - global_position).normalized()
				return charge_dir * speed * KAIZEN_LUNGE_MULT
		if _k_victim_ok():
			retreat_from = victim.global_position
		mode = 3
		timer_a = 0.8
		atk_cd = 1.5
		return Vector2.ZERO
	return charge_dir * speed * KAIZEN_LUNGE_MULT


func _k_retreat(delta: float) -> Vector2:
	timer_a -= delta
	if timer_a <= 0.0:
		mode = 0
		victim = null
		return Vector2.ZERO
	var away: Vector2 = global_position - retreat_from
	if away.length() < 1.0:
		away = Vector2.from_angle(randf() * TAU)
	return away.normalized() * speed


func _bite(t: Node2D, dmg: float, bleed: bool) -> void:
	var d: float = dmg * (1.08 if empower_time > 0.0 else 1.0)
	if t is Player:
		var pl: Player = t as Player
		pl.take_damage(d, global_position)
		if bleed:
			pl.apply_bleed(data.parametro_c, data.parametro_b)
	elif t is Enemy:
		var en: Enemy = t as Enemy
		en.take_raw_damage(d, self)
		if bleed and en.alive:
			en.apply_poison(data.parametro_c, data.parametro_b)


## Ao matar um inimigo, ganha 25% do atributo em que ele mais supera a Minhoca (vida, dano ou velocidade).
func absorb(v: Enemy) -> void:
	if data == null or data.comportamento != "minhoca":
		return
	var r_hp: float = v.max_hp / maxf(max_hp, 1.0)
	var r_dmg: float = v.damage / maxf(damage, 0.1)
	var r_spd: float = v.speed / maxf(speed, 1.0)
	if r_hp >= r_dmg and r_hp >= r_spd:
		var g: float = v.max_hp * KAIZEN_ABSORB
		max_hp = minf(KAIZEN_MAX_HP, max_hp + g)
		hp = minf(max_hp, hp + g)
	elif r_dmg >= r_spd:
		damage += v.damage * KAIZEN_ABSORB
	else:
		speed = minf(KAIZEN_MAX_SPEED, speed + v.speed * KAIZEN_ABSORB)
	run.fx_burst(global_position, Color(1.0, 0.4, 0.4), 6, 16.0)


# ----------------------------------------------------------- desenho
func _tint(c: Color) -> Color:
	return c.lerp(Color(1, 1, 1), clampf(flash * 0.75, 0.0, 0.85))


func _draw() -> void:
	if _dd() == null:
		return
	if burrowed:
		_draw_mound()
		return
	if draw_placeholder:
		if Quality.shadows:
			draw_circle(Vector2(0, radius * 0.7), radius * 0.9, Color(0, 0, 0, 0.28))
		_draw_body()
	if hp < max_hp and not is_boss:
		var w: float = maxf(18.0, radius * 2.0)
		var y: float = -radius - 8.0
		draw_rect(Rect2(-w * 0.5, y, w, 3.0), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(-w * 0.5, y, w * clampf(hp / max_hp, 0.0, 1.0), 3.0), Color(0.9, 0.3, 0.35))
	if elite:
		draw_arc(Vector2.ZERO, radius + 5.0, 0.0, TAU, 28, Color(1.0, 0.8, 0.2, 0.6 + 0.3 * sin(anim_t * 5.0)), 2.0)
		var font: Font = UIKit.font()
		var label: String = display_name()
		var sz: Vector2 = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8)
		draw_string(font, Vector2(-sz.x * 0.5, -radius - 14.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.9, 0.5))
	if weaken_time > 0.0:
		draw_arc(Vector2.ZERO, radius + 8.0, 0.0, TAU, 20, Color(0.5, 1.0, 0.8, 0.55), 1.5)
	if mark_time > 0.0:
		draw_colored_polygon(PackedVector2Array([Vector2(0, -radius - 20.0), Vector2(5, -radius - 14.0), Vector2(0, -radius - 8.0), Vector2(-5, -radius - 14.0)]), Color(1.0, 0.85, 0.3, 0.9))
	if empower_time > 0.0:
		draw_arc(Vector2.ZERO, radius + 3.0, 0.0, TAU, 20, Color(0.5, 0.95, 1.0, 0.7), 1.5)
	if root_time > 0.0:
		draw_arc(Vector2.ZERO, radius + 6.0, 0.0, TAU, 20, Color(0.5, 1.0, 0.4, 0.8), 2.0)


func _draw_body() -> void:
	var d: EnemyData = _dd()
	var col: Color = _tint(d.cor)
	var det: Color = _tint(d.cor_detalhe)
	var id: String = d.id
	var wob: float = sin(anim_t * 9.0) * 1.5
	if id == "cortarraiz":
		var f: Vector2 = look_dir
		var s: Vector2 = f.orthogonal()
		draw_colored_polygon(PackedVector2Array([f * radius * 1.5, s * radius * 0.8 - f * radius * 0.8, -f * radius * 0.3, -s * radius * 0.8 - f * radius * 0.8]), col)
		draw_circle(f * radius * 0.3, 2.5, det)
	elif id == "flor_ruptura":
		for i in 6:
			var a: float = anim_t * 0.8 + float(i) * TAU / 6.0
			draw_circle(Vector2.from_angle(a) * radius * 0.8, radius * 0.45, col)
		draw_circle(Vector2.ZERO, radius * 0.55, det)
	elif id == "casca_tumulo":
		draw_circle(Vector2.ZERO, radius, col)
		draw_arc(Vector2.ZERO, radius * 0.7, 0.0, TAU, 6, det, 3.0)
		draw_circle(Vector2.ZERO, radius * 0.3, det)
	elif id == "esporideo":
		draw_circle(Vector2.ZERO, radius, col)
		for i in 5:
			var a2: float = float(i) * TAU / 5.0 + anim_t * 0.5
			draw_circle(Vector2.from_angle(a2) * radius * 0.9, 3.5, det)
	elif id == "parasita_sinal":
		draw_circle(Vector2.ZERO, radius * 0.8, col)
		draw_arc(Vector2.ZERO, radius * 1.3 + wob, 0.0, TAU, 16, det, 1.5)
		draw_circle(Vector2(0, -2), 2.5, det)
	elif id == "anomalia":
		draw_circle(Vector2.ZERO, radius, col)
		for i in 7:
			var a3: float = float(i) * TAU / 7.0 + anim_t
			var p0: Vector2 = Vector2.from_angle(a3) * radius
			draw_line(p0, p0 * 1.4, det, 3.0)
		draw_circle(Vector2(-4, -3), 2.5, det)
		draw_circle(Vector2(4, -3), 2.5, det)
	elif id == "ninho":
		var pulse: float = 1.0 + 0.08 * sin(anim_t * 3.0)
		draw_circle(Vector2.ZERO, radius * pulse, col)
		draw_circle(Vector2(-8, -6), radius * 0.5, _tint(d.cor.lightened(0.15)))
		draw_circle(Vector2(8, -4), radius * 0.45, _tint(d.cor.lightened(0.1)))
		draw_circle(Vector2(0, 8), radius * 0.4, det)
		var w: float = 44.0
		draw_rect(Rect2(-w * 0.5, -radius - 12.0, w, 4.0), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(-w * 0.5, -radius - 12.0, w * clampf(hp / max_hp, 0.0, 1.0), 4.0), Color(0.95, 0.45, 0.7))
	else:
		draw_circle(Vector2(0, wob * 0.3), radius, col)
		draw_circle(Vector2(-3, -2 + wob * 0.3), 2.0, det)
		draw_circle(Vector2(3, -2 + wob * 0.3), 2.0, det)
