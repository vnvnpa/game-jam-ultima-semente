class_name Gardener
extends Boss
## Jardineiro Vazio (GDD 7.2 e 14.1): máquina antiga com disparos
## direcionados, raízes que cercam o jogador e janelas de vulnerabilidade.
## Fica blindado na maior parte do tempo; só recebe dano com o núcleo exposto.
## Fase 2 (<50% de vida): mais disparos, janelas mais curtas e invocações.
## parametro_a = dano de cada disparo; parametro_b = dano das raízes.

const SHIELDED_TIME: float = 6.0
const EXPOSED_TIME_P1: float = 7.0
const EXPOSED_TIME_P2: float = 5.5

@export_group("Blindado: tapa e vinhas")
## Velocidade de perseguição enquanto blindado (o Kael anda a 190).
@export var chase_speed_p1: float = 165.0
@export var chase_speed_p2: float = 200.0
@export var slap_damage: float = 5.0
@export var slap_windup: float = 0.45
@export var slap_cooldown: float = 5.0
@export var slap_reach_extra: float = 22.0
## Vinhas do tapa: prende o Kael por `vine_seconds` com `vine_dps` de dano por segundo.
@export var vine_seconds: float = 8.0
@export var vine_dps: float = 3.0
@export_group("Blindado: armadilha de vinhas + dash")
## Blindado e a esta distância (px) do Kael: invoca vinhas do chão nele, e se o prender dá um dash e bate.
@export var vine_cast_dist: float = 400.0
@export var vine_trap_radius: float = 52.0
@export var vine_trap_delay: float = 0.8
@export var vine_cast_cooldown: float = 9.0
@export var dash_speed: float = 620.0
@export var dash_max_time: float = 0.7
@export_group("Exposto: fugir e atirar")
@export var kite_speed_p1: float = 110.0
@export var kite_speed_p2: float = 140.0
@export var kite_flee_dist: float = 260.0
@export var kite_hold_dist: float = 400.0
@export var shot_spread: float = 44.0
@export_group("")

var vulnerable: bool = false
var cycle_t: float = 5.0
var shoot_t: float = 2.5
var roots_t: float = 6.0
var shield_text_cd: float = 0.0
var slap_cd: float = 3.0
var slap_wind: float = 0.0
var vine_cast_cd: float = 2.0
var trap_t: float = 0.0
var trap_pos: Vector2 = Vector2.ZERO
var dash_t: float = 0.0


func _behavior(delta: float, dir: Vector2, dist: float, _target: Vector2) -> Vector2:
	if phase == 1 and hp < max_hp * 0.5:
		phase = 2
		run.notify("O Jardineiro acelera os ciclos! Fase 2.", Color(1.0, 0.6, 0.4), "boss")
	var fast: float = 1.0 if phase == 1 else 0.75
	shield_text_cd = maxf(0.0, shield_text_cd - delta)
	if run.boss_immune_time > 0.0:
		return Vector2.ZERO
	slap_cd = maxf(0.0, slap_cd - delta)
	vine_cast_cd = maxf(0.0, vine_cast_cd - delta)
	cycle_t -= delta
	if cycle_t <= 0.0:
		vulnerable = not vulnerable
		if vulnerable:
			cycle_t = EXPOSED_TIME_P1 if phase == 1 else EXPOSED_TIME_P2
			slap_wind = 0.0   # núcleo exposto cancela tapa, armadilha e dash
			trap_t = 0.0
			dash_t = 0.0
			run.notify("Núcleo exposto! Ataque agora!", UIKit.COL_WARN, "alert")
		else:
			cycle_t = SHIELDED_TIME * fast
		run.fx_ring(global_position, radius * 2.2, Color(1.0, 0.85, 0.4) if vulnerable else Color(0.5, 0.8, 1.0), 0.5)
	shoot_t -= delta
	if shoot_t <= 0.0:
		if vulnerable or dist > 240.0:   # blindado e colado no Kael: só bate, não atira
			shoot_t = (3.8 if vulnerable else 2.8) * fast
			_pattern_shots()
		else:
			shoot_t = 0.4
	roots_t -= delta
	if roots_t <= 0.0 and not vulnerable:
		roots_t = 7.0 * fast
		_pattern_roots()
	summon_timer -= delta
	if summon_timer <= 0.0:
		summon_timer = 18.0 if phase == 1 else 9.0
		_pattern_summon()
	if slap_wind > 0.0:
		slap_wind -= delta
		if slap_wind <= 0.0:
			_do_slap()
		return Vector2.ZERO
	if vulnerable:
		return _kite(dir, dist)
	return _chase_for_slap(dir, dist)


## Blindado: persegue o Kael. A `vine_cast_dist` px invoca vinhas do chão nele; se o prender,
## dá um dash até ele e bate (tapa). Sem isso, bate normalmente ao chegar perto.
func _chase_for_slap(dir: Vector2, dist: float) -> Vector2:
	var pl: Player = run.player
	var contact: float = radius + Player.RADIUS
	var reach: float = contact + slap_reach_extra
	if trap_t > 0.0:   # invocando as vinhas: parado
		trap_t -= get_physics_process_delta_time()
		if trap_t <= 0.0:
			_resolve_trap()
		return Vector2.ZERO
	if dash_t > 0.0:
		dash_t -= get_physics_process_delta_time()
		if pl == null or pl.dead or dist <= reach - 6.0:
			dash_t = 0.0
			if pl != null and not pl.dead:
				_begin_slap(reach)
			return Vector2.ZERO
		return dir * dash_speed
	if pl != null and not pl.dead and slap_cd <= 0.0 and dist <= reach:
		_begin_slap(reach)
		return Vector2.ZERO
	if pl != null and not pl.dead and vine_cast_cd <= 0.0 and dist < vine_cast_dist \
			and pl.vine_time <= 0.0 and pl.vine_immunity <= 0.0:
		_start_vine_cast()
		return Vector2.ZERO
	if dist <= contact + 10.0:
		return Vector2.ZERO
	return _steer(dir) * (chase_speed_p1 if phase == 1 else chase_speed_p2)


func _begin_slap(reach: float) -> void:
	slap_wind = slap_windup
	play_event(&"slam", slap_windup)
	run.fx_ring(global_position, reach, Color(0.6, 1.0, 0.4), slap_windup)


## Marca no chão o ponto onde o Kael estará; as vinhas brotam ali depois do aviso.
func _start_vine_cast() -> void:
	var delay: float = vine_trap_delay * (1.0 if phase == 1 else 0.8)
	vine_cast_cd = vine_cast_cooldown * (1.0 if phase == 1 else 0.7)
	trap_t = delay
	trap_pos = run.predict_player_pos(delay)
	play_event(&"roots", delay)
	run.spawn_vine_trap(trap_pos, vine_trap_radius, delay)
	AudioManager.play_sfx("alert", 0.8, -6.0)


## As vinhas brotaram: se prenderam o Kael, o Jardineiro dá o dash e vai bater; se ele escapou, volta a perseguir.
func _resolve_trap() -> void:
	var pl: Player = run.player
	if pl == null or pl.dead:
		return
	if pl.global_position.distance_to(trap_pos) > vine_trap_radius + Player.RADIUS * 0.6:
		return
	if pl.apply_vines(vine_seconds, vine_dps):
		slap_cd = 0.0
		dash_t = dash_max_time
		run.fx_ring(global_position, radius * 2.0, Color(0.6, 1.0, 0.4), 0.3)


## Tapa: 5 de dano e prende o Kael em vinhas (8 s, 3 de dano/s). Q (Ruptura) ou Espaço soltam.
func _do_slap() -> void:
	slap_cd = slap_cooldown * (1.0 if phase == 1 else 0.7)
	var pl: Player = run.player
	var reach: float = (radius + Player.RADIUS + slap_reach_extra) * 1.15
	run.fx_ring(global_position, reach, Color(0.5, 0.9, 0.3), 0.3)
	if pl == null or pl.dead or global_position.distance_to(pl.global_position) > reach:
		return   # errou: o Kael saiu durante o aviso
	pl.take_damage(slap_damage, global_position)
	pl.apply_vines(vine_seconds, vine_dps)
	run.shake(5.0)
	AudioManager.play_sfx("boss", 1.0, -4.0)


## Exposto: foge do Kael, mantém distância (contornando, para não encurralar) e atira.
func _kite(dir: Vector2, dist: float) -> Vector2:
	var spd: float = kite_speed_p1 if phase == 1 else kite_speed_p2
	if dist < kite_flee_dist:
		return _steer((-dir + dir.orthogonal() * strafe_side * 0.6).normalized()) * spd
	if dist > kite_hold_dist + 80.0:
		return _steer(dir) * spd * 0.8
	return _steer(dir.orthogonal() * strafe_side) * spd * 0.4


## Sem dano de contato: o corpo a corpo do Jardineiro é o tapa.
func _has_contact() -> bool:
	return false


## Leque inteligente: o tiro central vai no ponto de interceptação (onde o Kael estará quando
## a bala chegar) e os outros cobrem as laterais desse ponto.
func _pattern_shots() -> void:
	play_event(&"shoot", 0.4)
	var pl: Player = run.player
	if pl == null or pl.dead:
		return
	var spd: float = 260.0 if phase == 1 else 285.0
	var aim: Vector2 = run.lead_point(global_position, spd)
	var perp: Vector2 = (aim - global_position).orthogonal().normalized()
	var offs: Array = [0.0, -1.0, 1.0]
	if phase > 1:
		offs.append(2.0 * (1.0 if randf() < 0.5 else -1.0))
	for k in offs:
		var tgt: Vector2 = aim + perp * float(k) * shot_spread
		var p: Projectile = run.new_projectile()
		p.friendly = false
		p.dir = (tgt - global_position).normalized()
		p.speed = spd
		p.damage = data.parametro_a
		p.life = 3.0
		p.radius = 7.0
		p.color = Color(1.0, 0.7, 0.3)
		p.position = global_position + p.dir * (radius + 6.0)
		run.spawn_projectile(p)
	AudioManager.play_sfx("spit", 0.7, -4.0)


## Raízes no chão inteligentes: a 1ª no ponto previsto do Kael, as outras cercando-o em volta.
func _pattern_roots() -> void:
	play_event(&"roots", 0.75)
	var pl: Player = run.player
	if pl == null or pl.dead:
		return
	run.spawn_smart_slams(4 if phase == 1 else 6, 58.0, data.parametro_b, 1.0, 0.2)
	AudioManager.play_sfx("alert", 0.7, -6.0)


func take_damage(amount: float, _tag: String = "") -> void:
	if not alive or run == null:
		return
	if not vulnerable:
		flash = maxf(flash, 0.2)
		if shield_text_cd <= 0.0:
			shield_text_cd = 1.2
			run.float_text(global_position + Vector2(0.0, -radius - 12.0), "Blindado", Color(0.6, 0.8, 1.0))
		return
	super.take_damage(amount, _tag)


## Veneno e outros danos contínuos também respeitam a blindagem.
func _apply_dot(amount: float) -> void:
	if not vulnerable:
		return
	super._apply_dot(amount)


## Animação de base: blindado ou com o núcleo exposto.
func _base_anim() -> StringName:
	return &"exposed" if vulnerable else &"shielded"


func _draw() -> void:
	if data == null:
		return
	if draw_placeholder:
		draw_circle(Vector2(0, radius * 0.8), radius * 1.1, Color(0, 0, 0, 0.3))
		var col: Color = _tint(data.cor)
		for i in 8:
			var a: float = float(i) * TAU / 8.0 + sin(anim_t * 0.5 + float(i)) * 0.12
			var p1: Vector2 = Vector2.from_angle(a) * radius * 0.9
			var p2: Vector2 = Vector2.from_angle(a + sin(anim_t * 0.8 + float(i)) * 0.25) * radius * 1.8
			draw_line(p1, p2, Color(0.25, 0.35, 0.22), 6.0)
			draw_line(p1, p2, Color(0.45, 0.6, 0.35), 2.0)
		draw_circle(Vector2.ZERO, radius, col)
		draw_arc(Vector2.ZERO, radius * 0.8, anim_t * 0.6, anim_t * 0.6 + TAU * 0.75, 18, data.cor_detalhe, 3.0)
		draw_arc(Vector2.ZERO, radius * 0.55, -anim_t, -anim_t + TAU * 0.6, 14, col.lightened(0.25), 3.0)
	var pulse: float = 0.6 + 0.4 * sin(anim_t * 5.0)
	if vulnerable:
		if draw_placeholder:
			draw_circle(Vector2.ZERO, radius * 0.42, Color(1.0, 0.85, 0.3, 0.4 + 0.5 * pulse))
			draw_circle(Vector2.ZERO, radius * 0.22, Color(1.0, 1.0, 0.8))
		draw_arc(Vector2.ZERO, radius + 8.0, 0.0, TAU, 32, Color(1.0, 0.85, 0.3, 0.6 + 0.3 * pulse), 3.0)
	elif draw_placeholder:
		draw_circle(Vector2.ZERO, radius * 0.3, Color(0.35, 0.4, 0.45))
		draw_arc(Vector2.ZERO, radius + 8.0, 0.0, TAU, 32, Color(0.5, 0.8, 1.0, 0.45 + 0.2 * pulse), 3.0)
	if run != null and run.state.has_special("consciencia_rede"):
		var font: Font = UIKit.font()
		var txt: String = "%s em %.0fs" % ["Fecha" if vulnerable else "Núcleo expõe", maxf(0.0, cycle_t)]
		var sz: Vector2 = font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8)
		draw_string(font, Vector2(-sz.x * 0.5, -radius - 30.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.7, 0.95, 1.0))
