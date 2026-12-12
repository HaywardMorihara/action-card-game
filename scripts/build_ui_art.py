#!/usr/bin/env python3
"""Create simple pixel UI panels and target indicators (Pillow required)."""
from pathlib import Path
from PIL import Image, ImageDraw
P=['#e4a672','#b86f50','#743f39','#3f2832','#9e2835','#e53b44','#fb922b','#ffe762','#63c64d','#327345','#193d3f','#4f6781','#afbfd2','#ffffff','#2ce8f4','#0484d1']
OUT=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/ui'
OUT.mkdir(parents=True,exist_ok=True)

def panel(name, body, top, low, accent, state):
 im=Image.new('RGBA',(48,48),P[body]);d=ImageDraw.Draw(im)
 # Solid material bands and corner joints, designed as a tileable 8px nine patch.
 d.rectangle((0,0,47,3),fill=P[top]);d.rectangle((0,4,3,43),fill=P[top]);
 d.rectangle((44,4,47,43),fill=P[low]);d.rectangle((0,44,47,47),fill=P[low]);
 d.rectangle((4,4,7,7),fill=P[accent]);d.rectangle((40,4,43,7),fill=P[accent]);
 d.rectangle((4,40,7,43),fill=P[low]);d.rectangle((40,40,43,43),fill=P[low]);
 if state=='focus':
  d.rectangle((12,4,35,5),fill=P[accent]);d.rectangle((12,42,35,43),fill=P[accent]);
 elif state=='pressed':
  d.rectangle((4,4,43,5),fill=P[low]);d.rectangle((4,6,5,41),fill=P[low]);
 elif state=='hover':
  d.rectangle((12,4,35,5),fill=P[accent])
 im.save(OUT/(name+'.png'))
for args in [('panel_normal',2,0,3,1,'normal'),('panel_hover',2,7,2,6,'hover'),('panel_focus',2,7,3,13,'focus'),('panel_pressed',2,1,3,0,'pressed'),('panel_disabled',10,11,3,11,'disabled')]: panel(*args)

# Focus is drawn on top of the current Button state. Draw only white marks;
# a full opaque panel would hide its hover/pressed border and body.
focus_overlay=Image.new('RGBA',(48,48),(0,0,0,0));d=ImageDraw.Draw(focus_overlay)
d.rectangle((12,4,35,5),fill=P[13]);d.rectangle((12,42,35,43),fill=P[13])
focus_overlay.save(OUT/'panel_focus_overlay.png')

# Aiming reticle: adjacent cool and warm pixels provide a light/dark cue over
# snow, sand and dark foliage; four gently pulsing frames, no dark contour.
ret=Image.new('RGBA',(64,16),(0,0,0,0))
for i in range(4):
 im=Image.new('RGBA',(16,16),(0,0,0,0));d=ImageDraw.Draw(im); o=[0,1,0,-1][i]
 for xy in [(7,1+o,8,4+o),(7,11-o,8,14-o),(1+o,7,4+o,8),(11-o,7,14-o,8)]:d.rectangle(xy,fill=P[11])
 for xy in [(8,1+o,8,4+o),(8,11-o,8,14-o),(1+o,8,4+o,8),(11-o,8,14-o,8)]:d.rectangle(xy,fill=P[7])
 d.rectangle((7,7,8,8),fill=P[13]);ret.paste(im,(16*i,0))
ret.save(OUT/'target_reticle.png')
