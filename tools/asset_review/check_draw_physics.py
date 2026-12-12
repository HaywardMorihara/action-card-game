#!/usr/bin/env python3
"""Run game-scene draw regressions and fail on Godot's nonfatal errors."""
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[2]
if not (ROOT/'world').is_dir():
    print('SKIP: draw physics checks require the game checkout')
    sys.exit(0)
if not (ROOT/'world/pickups/DrawPickup.tscn').is_file():
    sys.exit('FAIL: game world exists but DrawPickup.tscn is missing')
GODOT = os.environ.get('GODOT_BIN', 'godot')
SCRIPTS = ('test_draw_pickup.gd', 'test_draw_teardown.gd', 'test_lightning_pickup.gd')
version = subprocess.run([GODOT, '--version'], text=True, capture_output=True, check=True).stdout.strip()
if not version.startswith('4.3.'):
    sys.exit(f'Godot 4.3 required; got {version}')
with tempfile.TemporaryDirectory(prefix='acg-draw-physics-') as tmp:
    env=os.environ.copy()
    for key, folder in [('XDG_DATA_HOME','data'),('XDG_CONFIG_HOME','config'),('XDG_CACHE_HOME','cache')]:
        env[key]=str(Path(tmp)/folder)
    for script in SCRIPTS:
        path=f'res://tools/asset_review/{script}'
        result=subprocess.run([GODOT,'--headless','--path',str(ROOT),'--script',path],env=env,text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=60)
        print(result.stdout,end='')
        # Godot can print a physics error yet exit successfully. Treat it and
        # all other engine/script errors as regression failures.
        if result.returncode or re.search(r'(?m)^(?:SCRIPT ERROR|ERROR:|USER ERROR:)',result.stdout):
            sys.exit(f'FAIL: {script} returned {result.returncode} or logged an engine error')
print('PASS: physics regression scripts exited without Godot errors')
