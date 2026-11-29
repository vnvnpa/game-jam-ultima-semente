class_name Quality
extends RefCounted
## Níveis de qualidade/desempenho (Batata, Baixa, Média, Alta). Tudo que pesa
## na CPU/GPU consulta estes valores estáticos; GameManager chama set_level().
## Edite PRESETS para balancear. "auto" (em GameManager) começa em Média e
## desce sozinho se o FPS cair.

const LEVELS: Array = ["batata", "baixa", "media", "alta"]
const LEVEL_NAMES: Dictionary = {"batata": "Batata", "baixa": "Baixa", "media": "Média", "alta": "Alta"}
const LEVEL_INFO: Dictionary = {
	"batata": "Para PCs muito fracos: menos inimigos (≈45%), 25% da decoração do chão, sem música, sem partículas e números de dano, lógica a 30 Hz, render em 720p fixo (pixel), sem fundos do menu.",
	"baixa": "Menos inimigos (≈65%), efeitos reduzidos, render em 720p fixo (pixel) e redesenho mais econômico.",
	"media": "Equilíbrio: quase tudo ligado, com limites de efeitos e coletáveis.",
	"alta": "Tudo ligado, sem cortes (comportamento original).",
}
const RESOLUTIONS: Array = [Vector2i(1280, 720), Vector2i(1024, 576), Vector2i(960, 540), Vector2i(854, 480), Vector2i(640, 360)]

const PRESETS: Dictionary = {
	"batata": {"decor_mult": 0.25, "cap_mult": 0.45, "fx_max": 10, "fx_burst": 0.0, "redraw_every": 1, "physics_hz": 30, "shadows": false, "vignettes": false, "hud_ms": 120, "music": false, "sfx_pool": 4, "menu_bg": false, "pixel_render": true, "max_steps": 2, "cull_dist": 1000.0, "proj_max": 80, "drops_max": 60, "damage_numbers": false},
	"baixa": {"decor_mult": 0.5, "cap_mult": 0.65, "fx_max": 30, "fx_burst": 0.5, "redraw_every": 2, "physics_hz": 60, "shadows": false, "vignettes": false, "hud_ms": 66, "music": true, "sfx_pool": 8, "menu_bg": true, "pixel_render": true, "max_steps": 2, "cull_dist": 1200.0, "proj_max": 140, "drops_max": 100, "damage_numbers": true},
	"media": {"decor_mult": 1.0, "cap_mult": 0.85, "fx_max": 60, "fx_burst": 1.0, "redraw_every": 1, "physics_hz": 60, "shadows": true, "vignettes": true, "hud_ms": 33, "music": true, "sfx_pool": 12, "menu_bg": true, "pixel_render": false, "max_steps": 8, "cull_dist": 1400.0, "proj_max": 200, "drops_max": 140, "damage_numbers": true},
	"alta": {"decor_mult": 1.0, "cap_mult": 1.0, "fx_max": 100, "fx_burst": 1.0, "redraw_every": 1, "physics_hz": 60, "shadows": true, "vignettes": true, "hud_ms": 0, "music": true, "sfx_pool": 12, "menu_bg": true, "pixel_render": false, "max_steps": 8, "cull_dist": 1800.0, "proj_max": 240, "drops_max": 160, "damage_numbers": true},
}

## Distância (ao quadrado) do jogador além da qual o inimigo nem é redesenhado.
const VIEW_DIST_SQ: float = 640.0 * 640.0

static var level: String = "media"
static var cap_mult: float = 0.85
static var fx_max: int = 60
static var fx_burst: float = 1.0
static var redraw_every: int = 1
static var physics_hz: int = 60
static var shadows: bool = true
static var vignettes: bool = true
static var hud_ms: int = 33
static var music: bool = true
static var sfx_pool: int = 12
static var cull_dist: float = 1400.0
static var proj_max: int = 200
static var drops_max: int = 140
static var damage_numbers: bool = true
static var menu_bg: bool = true
static var decor_mult: float = 1.0
static var pixel_render: bool = false


static func set_level(id: String) -> void:
	var key: String = id if PRESETS.has(id) else "media"
	var p: Dictionary = PRESETS[key]
	level = key
	cap_mult = float(p["cap_mult"])
	fx_max = int(p["fx_max"])
	fx_burst = float(p["fx_burst"])
	redraw_every = int(p["redraw_every"])
	physics_hz = int(p["physics_hz"])
	shadows = bool(p["shadows"])
	vignettes = bool(p["vignettes"])
	hud_ms = int(p["hud_ms"])
	music = bool(p["music"])
	sfx_pool = int(p["sfx_pool"])
	cull_dist = float(p["cull_dist"])
	proj_max = int(p["proj_max"])
	drops_max = int(p["drops_max"])
	damage_numbers = bool(p["damage_numbers"])
	menu_bg = bool(p["menu_bg"])
	decor_mult = float(p["decor_mult"])
	pixel_render = bool(p["pixel_render"])
	Engine.max_physics_steps_per_frame = int(p["max_steps"])
	Engine.physics_ticks_per_second = physics_hz


## Próximo nível mais leve ("" se já está no mínimo).
static func lower_than(id: String) -> String:
	var i: int = LEVELS.find(id)
	if i <= 0:
		return ""
	return str(LEVELS[i - 1])
