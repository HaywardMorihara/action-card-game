#!/usr/bin/env python3
"""Supplementary boss blob actions drawn at the original 5x pixel scale."""
from pathlib import Path
from PIL import Image
OUT=Path(__file__).resolve().parents[1]/'assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/boss'
OUT.mkdir(parents=True,exist_ok=True)
C={'R':(229,59,68,255),'O':(251,146,43,255),'E':(63,40,50,255),'S':(0,0,0,0),'Y':(255,231,98,255)}
# Each character is one source-scale pixel; 5x nearest-neighbor gives 80px.
regular=['................','................','................','................','......RRRR......','....RRRRRRRR....','...RROORRRRRR...','...RORRRRRRRR...','..RRRRRRERRERR..','..RRRRRRERRERR..','..RRRRRRRRRRRR..','..RRRRRRRRRRRR..','..RRRRRRRRRRRR..','..RRRRRRRRRRRR..','..SRRRRRRRRRRS..','...SSSSSSSSSS...']
compressed=['................','................','................','................','................','................','................','.....RRRRRR.....','...RRRRRRRRRR...','..RROOORRRRRRR..','.RRORRRRERRERRR.','.RRRRRRRERRERRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.SRRRRRRRRRRRRS.','..SSSSSSSSSSSS..']
windup=['................','................','................','................','................','................','................','....RRRRRRRR....','..RRRRRRRRRRRR..','.RROOORRRRRRRRR.','.RORRRRREERREER.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','..RRRRRRRRRRRR..','................']
rising=['................','......RRRR......','.....RRRRRR.....','....RRORRRRR....','...RRORRERRER...','...RORRRERRER...','...RRRRRRRRRR...','...RRRRRRRRRR...','...RRRRRRRRRR...','...RRRRRRRRRR...','....RRRRRRRR....','....RRRRRRRR....','.....RRRRRR.....','.....RRRRRR.....','................','................']
impact=['................','................','................','................','................','................','................','.....RRRRRR.....','....RRRRRRRR....','..RRRRRRRRRRRR..','.RROOOORRRRRRRR.','.RRRRRRREERREER.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','..RRRRRRRRRRRR..','................']
# Warm highlight on hit uses the original orange plus a small yellow flare.
hit_flash=['................','................','................','................','......RRRR......','....ROOORRRR....','...ROYYOORRRR...','...ROOORRRRRR...','..RRRRRRERRERR..','..RRRRRRERRERR..','..RRRRRRRRRRRR..','..RRRRRRRRRRRR..','..RRRRRRRRRRRR..','..RRRRRRRRRRRR..','..SRRRRRRRRRRS..','...SSSSSSSSSS...']
hurt=['................','................','................','................','.....RRRRRR.....','...RRRRRRRRRR...','..RROORRRRRRRR..','..RORRRRRRRRRR..','.RRRRRRREERREER.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.RRRRRRRRRRRRRR.','.SRRRRRRRRRRRRS.','..SSSSSSSSSSSS..']
hurt=[r.replace(' ','') for r in hurt]
hit_flash=[row.translate(str.maketrans({'R':'O','O':'Y'})) for row in hit_flash]
flatten=['................','................','................','................','................','................','................','................','................','................','................','..RRRRRRRRRRRR..','.RROOORREEERREE.','.RRRRRRRRRRRRRR.','SRRRRRRRRRRRRRRS','.SSSSSSSSSSSSSS.']
puddle=['................','................','................','................','................','................','................','................','................','................','................','................','................','...RRRRRRRRRR...','..SRRRRRRRRRRS..','...SSSSSSSSSS...']
vanish=['................']*16

def raster(rows):
 assert len(rows)==16 and all(len(row)==16 for row in rows),[(i,len(row)) for i,row in enumerate(rows) if len(row)!=16]
 im=Image.new('RGBA',(16,16))
 for y,row in enumerate(rows):
  for x,c in enumerate(row):
   if c!='.':im.putpixel((x,y),C[c])
 return im.resize((80,80),Image.Resampling.NEAREST)
def sheet(name,frames):
 out=Image.new('RGBA',(80*len(frames),80))
 for i,rows in enumerate(frames):out.paste(raster(rows),(80*i,0))
 out.save(OUT/(name+'.png'))
animations={'attack':[compressed,windup,rising,impact,regular], 'hit':[hurt,hit_flash,regular], 'death':[hurt,compressed,flatten,puddle,vanish]}
for name,frames in animations.items():sheet('boss_'+name,frames)
# Optional separate shadow; vary sprite opacity in Godot if desired.
shadow=['................']*14+['...EEEEEEEEEE...','....EEEEEEEE....']
sheet('boss_shadow',[shadow])

# Original 19-frame source sheet remains untouched. The atlas uses it directly
# for the existing blob scene's movement and idle sequence/timing.
lines=['[gd_resource type="SpriteFrames" load_steps=37 format=3]','',
 '[ext_resource type="Texture2D" path="res://assets/art/asset_packs/rpg_asset_pack_v2.0/entities/monsters/bosses/boss-blob.png" id="original"]']
for action in animations:
 lines.append(f'[ext_resource type="Texture2D" path="res://assets/art/asset_packs/rpg_asset_pack_v2.0/expansion/boss/boss_{action}.png" id="{action}"]')
lines.append('')
for i in range(19):
 lines += [f'[sub_resource type="AtlasTexture" id="original_{i}"]','atlas = ExtResource("original")',f'region = Rect2({80*i}, 0, 80, 80)','']
for action,frames in animations.items():
 for i in range(len(frames)):
  lines += [f'[sub_resource type="AtlasTexture" id="{action}_{i}"]',f'atlas = ExtResource("{action}")',f'region = Rect2({80*i}, 0, 80, 80)','']
lines += ['[resource]','animations = [']
entries=[('idle',['original_15','original_16','original_17','original_18'],[.2]*4,True),('move',[f'original_{i}' for i in range(17)],[.05]*17,True),('attack',[f'attack_{i}' for i in range(5)],[.25,.35,.15,.15,.2],False),('hit',[f'hit_{i}' for i in range(3)],[.12,.10,.18],False),('death',[f'death_{i}' for i in range(5)],[.15,.2,.2,.25,.1],False)]
for name,frames,durations,loop in entries:
 lines += ['{','"frames": [']
 for ref,duration in zip(frames,durations):lines += ['{',f'"duration": {duration},',f'"texture": SubResource("{ref}")','},']
 lines += ['],',f'"loop": {str(loop).lower()},',f'"name": &"{name}",','"speed": 1.0','},']
lines += [']','']
(OUT/'boss_blob_frames.tres').write_text('\n'.join(lines))
print('Built boss action sheets in',OUT)
