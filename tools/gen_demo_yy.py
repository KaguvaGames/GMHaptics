"""Writes the demo's .yy files and GMHaptics.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMHaptics_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_ghp_app')
write(os.path.join(d, 'obj_ghp_app.yy'), object_yy('obj_ghp_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_ghp_demo", "scr_ghp_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_ghp_demo', 'rm_ghp_demo.yy'), room_yy('rm_ghp_demo', ['obj_ghp_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMHaptics", "extensions/GMHaptics/GMHaptics.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMHaptics_API"] + SCRIPTS]
res += [("fnt_ghp", "fonts/fnt_ghp/fnt_ghp.yy")]  # tools/make_fonts.py
res += [("obj_ghp_app", "objects/obj_ghp_app/obj_ghp_app.yy"), ("rm_ghp_demo", "rooms/rm_ghp_demo/rm_ghp_demo.yy")]
write(os.path.join(G, 'GMHaptics.yyp'), project_yy('GMHaptics', res, ['rm_ghp_demo']))
print('ok', len(res), 'resources')
