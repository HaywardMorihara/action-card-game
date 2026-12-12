#!/usr/bin/env python3
"""Build the optional button Theme from the pack's nine-patch textures."""
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
BASE='assets/art/asset_packs/rpg_asset_pack_v2.0'
OUT=ROOT/BASE/'expansion/ui/ButtonTheme.tres'
states=['normal','hover','pressed','disabled','focus']
lines=['[gd_resource type="Theme" load_steps=12 format=3]','']
for state in states:
 texture_name='panel_focus_overlay.png' if state=='focus' else f'panel_{state}.png'
 lines.append(f'[ext_resource type="Texture2D" path="res://{BASE}/expansion/ui/{texture_name}" id="{state}"]')
lines += [f'[ext_resource type="FontFile" path="res://{BASE}/fonts/yoster-island/yoster.ttf" id="font"]','']
for state in states:
 lines += [f'[sub_resource type="StyleBoxTexture" id="{state}"]',f'texture = ExtResource("{state}")']
 for side in ['left','top','right','bottom']:
  lines += [f'texture_margin_{side} = 8.0', f'content_margin_{side} = 8.0']
 lines += ['axis_stretch_horizontal = 1','axis_stretch_vertical = 1']
 if state=='focus': lines += ['draw_center = false']
 lines += ['']
lines += ['[resource]', 'default_font = ExtResource("font")', 'default_font_size = 12']
for state in states: lines += [f'Button/styles/{state} = SubResource("{state}")']
for state in ['font_color','font_hover_color','font_pressed_color','font_focus_color','font_hover_pressed_color']:
 lines.append(f'Button/colors/{state} = Color(1, 1, 1, 1)')
lines += ['Button/colors/font_disabled_color = Color(0.6862745, 0.7490196, 0.8235294, 1)','Button/font_sizes/font_size = 12','']
OUT.write_text('\n'.join(lines))
print('Wrote',OUT.relative_to(ROOT))
