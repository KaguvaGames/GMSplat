"""Writes the demo's .yy files and GMSplat.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMSplat_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12), "Other_72": (72, 7)}
d = os.path.join(G, 'objects', 'obj_sp_app')
write(os.path.join(d, 'obj_sp_app.yy'), object_yy('obj_sp_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_sp_demo", "scr_sp_pages", "scr_sp_stage", "scr_sp_cut", "scr_sp_flight", "scr_sp_dance", "scr_sp_fur", "scr_sp_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
SHADERS = ["shd_splat", "shd_sp_ball", "shd_sp_room", "shd_sp_world", "shd_sp_solid", "shd_sp_flat", "shd_sp_soft", "shd_sp_post"]
for s in SHADERS:
    write(os.path.join(G, 'shaders', s, s + '.yy'), shader_yy(s))
write(os.path.join(G, 'rooms', 'rm_sp_demo', 'rm_sp_demo.yy'), room_yy('rm_sp_demo', ['obj_sp_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMSplat", "extensions/GMSplat/GMSplat.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMSplat_API", "GMSplat_Tools"] + SCRIPTS]
res += [("obj_sp_app", "objects/obj_sp_app/obj_sp_app.yy"), ("rm_sp_demo", "rooms/rm_sp_demo/rm_sp_demo.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_sp", "fnt_sp_mono"]]  # tools/make_fonts.py
res += [(s, f"shaders/{s}/{s}.yy") for s in SHADERS]
files = [(f, n) for f in ["splat_demo"] for n in sorted(os.listdir(os.path.join(G, 'datafiles', f)))]
write(os.path.join(G, 'GMSplat.yyp'), project_yy('GMSplat', res, ['rm_sp_demo'], files))
print('ok', len(res), 'resources')
