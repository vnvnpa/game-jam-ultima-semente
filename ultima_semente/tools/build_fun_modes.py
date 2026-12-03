#!/usr/bin/env python3
"""Gera as 4 cenas dos modos de Diversão a partir das cenas de fase existentes (rode na raiz do projeto):
  fun_infinite_run.tscn  <- run.tscn          (Floresta, sem chefe, pressão crescente, perfil "infinito")
  fun_horde_run.tscn     <- heart_run.tscn    (Coração, muitos inimigos, perfil "horda")
  fun_gears_run.tscn     <- garden_run.tscn   (gears_map: 12 engrenagens)
  fun_bosses_run.tscn    <- garden_run.tscn   (arena_map: Guardião, Jardineiro e Coração em sequência)
Cada cena ganha World/FunMode (scripts/world/fun_mode.gd) e game_mode no nó raiz."""
import os, re
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
SC = os.path.join(ROOT, "scenes", "world")


def read(n):
    return open(os.path.join(SC, n), encoding="utf-8").read()


def set_prop(text, node_header, key, value):
    """Define `key = value` no bloco do nó (troca a linha existente ou insere após a linha `script =`)."""
    i = text.index(node_header)
    j = text.find("\n[node", i + 1)
    j = len(text) if j < 0 else j
    block = text[i:j]
    line = "%s = %s" % (key, value)
    if re.search(r"^%s = .*$" % re.escape(key), block, re.M):
        block = re.sub(r"^%s = .*$" % re.escape(key), line.replace("\\", "\\\\"), block, count=1, flags=re.M)
    else:
        m = re.search(r"^script = .*$", block, re.M)
        if m:
            block = block[:m.end()] + "\n" + line + block[m.end():]
        else:
            nl = block.index("\n")
            block = block[:nl] + "\n" + line + block[nl:]
    return text[:i] + block + text[j:]


def make(base, out, mode, level_id, intro, profile, offset, first_elite, map_file=None, objectives=None, player_pos=None, drop_objectives=False):
    t = read(base)
    t = re.sub(r"load_steps=(\d+)", lambda m: "load_steps=%d" % (int(m.group(1)) + 1), t, count=1)
    t = t.replace('[node name="Run" type="Node2D"]', '[ext_resource type="Script" path="res://scripts/world/fun_mode.gd" id="96_fun_mode"]\n\n[node name="Run" type="Node2D"]', 1)
    if map_file:
        t = re.sub(r'res://scenes/world/\w+_map\.tscn" id="16_world_map"', 'res://scenes/world/%s" id="16_world_map"' % map_file, t, count=1)
    root = '[node name="Run" type="Node2D"]'
    t = set_prop(t, root, "game_mode", '"%s"' % mode)
    t = set_prop(t, root, "level_id", '"%s"' % level_id)
    t = set_prop(t, root, "starting_record", '""')
    t = set_prop(t, root, "intro_text", '"%s"' % intro)
    sd = '[node name="SpawnDirector" type="Node" parent="World"]'
    t = set_prop(t, sd, "profile_id", '"%s"' % profile)
    t = set_prop(t, sd, "time_offset", "%.1f" % offset)
    t = set_prop(t, sd, "first_elite_time", "%.1f" % first_elite)
    if objectives:
        for k, v in objectives.items():
            t = set_prop(t, '[node name="Objectives" type="Node" parent="World"]', k, v)
    if drop_objectives:
        t = re.sub(r'\[node name="Objectives" type="Node" parent="World"\]\n(?:(?!\[).*\n)*', "", t)
    if player_pos:
        t = re.sub(r'(\[node name="Player" parent="World" instance=ExtResource\("17_player"\)\]\nposition = )Vector2\([^)]*\)', r"\g<1>Vector2(%s, %s)" % player_pos, t, count=1)
    fm = '[node name="FunMode" type="Node" parent="World"]\nscript = ExtResource("96_fun_mode")\nmode = "%s"\nunique_name_in_owner = true\n\n' % mode
    t = t.replace('[node name="UI" type="CanvasLayer" parent="."]', fm + '[node name="UI" type="CanvasLayer" parent="."]', 1)
    open(os.path.join(SC, out), "w", encoding="utf-8").write(t)
    print("ok:", out)


make("run.tscn", "fun_infinite_run.tscn", "infinite", "region", "Modo Infinito: sobreviva o máximo que puder. A pressão só cresce. Extração na nave após 10:00.", "infinito", 0.0, 240.0)
make("heart_run.tscn", "fun_horde_run.tscn", "horde", "heart", "Modo Horda: resista 10 minutos a hordas enormes. Sem nave de extração.", "horda", 0.0, 120.0)
make("garden_run.tscn", "fun_gears_run.tscn", "gears", "garden", "Modo Engrenagens: ative as 12 engrenagens do Jardim resistindo às ondas.", "engrenagens", 300.0, 200.0, map_file="gears_map.tscn",
     objectives={"required": "12", "activation_time": "12.0", "growth_max": "2.0"})
make("garden_run.tscn", "fun_bosses_run.tscn", "bosses", "arena", "Modo Chefes: derrote o Guardião, o Jardineiro e o Coração em sequência. Reponha no posto entre as lutas.", "jardim", 0.0, 9999.0,
     map_file="arena_map.tscn", player_pos=("1800.0", "2060.0"), drop_objectives=True)
