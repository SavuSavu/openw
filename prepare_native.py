"""Stage the pinned native Cheetah dependency outside the small web project."""
from pathlib import Path
import shutil
import subprocess
import sys

root = Path(__file__).resolve().parent
cache = root / 'build' / 'Cheetah-Godot'
pin = '8994ad1fc7b04d5bd31e7e6879331229aaaa9dcc'
if not cache.exists():
    cache.parent.mkdir(exist_ok=True)
    subprocess.run(['git', 'clone', 'https://github.com/PurrNet/Cheetah-Godot.git', str(cache)], check=True)
subprocess.run(['git', '-C', str(cache), 'checkout', '--detach', pin], check=True)
target = root / 'build' / 'convoy'
for source in ['game', 'native']:
    shutil.copytree(root / source, target, ignore=shutil.ignore_patterns('.godot'), dirs_exist_ok=True)
shutil.copytree(cache / 'addons' / 'purr', target / 'addons' / 'purr', dirs_exist_ok=True)
(target / '.godot').mkdir(exist_ok=True)
(target / '.godot' / 'extension_list.cfg').write_text('res://addons/purr/purr.gdextension\n')
with (target / 'project.godot').open('a') as f:
    f.write('\n[cheetah]\nhosting_mode=0\n[autoload]\nPurr="*res://addons/purr/runtime/purr_runner.gd"\n[editor_plugins]\nenabled=PackedStringArray("res://addons/purr/plugin.cfg")\n')
scene=target/'main.tscn'
scene.write_text(scene.read_text().replace('load_steps=2','load_steps=4').replace('[node name="Bucuresti"', '''[ext_resource path="res://drivers.gd" type="Script" id="2"]
[ext_resource path="res://driver.tscn" type="PackedScene" id="3"]
[node name="Bucuresti"''')+'''
[node name="DriverList" type="Node3D" parent="."]
script=ExtResource("2")
prefab=ExtResource("3")
''')
for args in [['--import'],['--script','res://build_game.gd']]:
    subprocess.run([sys.argv[1] if len(sys.argv)>1 else 'godot','--headless','--path',str(target),*args],check=True)
