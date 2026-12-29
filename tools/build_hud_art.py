"""Non-destructive crop of approved generated sprite atlases. Source PNGs remain in art_sources."""
from pathlib import Path
from PIL import Image
import sys
ROOT=Path(__file__).resolve().parents[1]
src=ROOT/'art_sources'/'hud_v10'
src.mkdir(parents=True,exist_ok=True)
action_rows=[
'slash brace cleave shieldbash warcry ironwall executioner rally',
'bolt ward overload frost meteor arcane_shatter mana_shield wildfire',
'stab sidestep ambush sap flurry smoke assassinate venomblade',
'chop endure reckless headbutt whirlwind bloodrage tremor unyielding',
'palm meditate dragon pressure innerheal stillness comet renewal',
'smite bulwark judgement seal consecrate sanctuary divine atonement',
'shot cover aim pin rain frost_arrow sniper poison_arrow',
'curse boneguard drain bonebind raise plague soulrend deathward']
def grid(file,rows,cols):
    im=Image.open(file).convert('RGBA')
    for j in range(rows):
        for i in range(cols):
            yield im.crop((round(i*im.width/cols),round(j*im.height/rows),round((i+1)*im.width/cols),round((j+1)*im.height/rows)))
def crop_trans(im,margin=2):
    # Crop transparent outside only, no alteration of the generated illustration.
    b=im.getchannel('A').getbbox()
    if not b: raise ValueError('empty atlas cell')
    return im.crop((max(0,b[0]-margin),max(0,b[1]-margin),min(im.width,b[2]+margin),min(im.height,b[3]+margin)))
def save(im,path):
    path.parent.mkdir(parents=True,exist_ok=True)
    im.save(path,optimize=True)
def process(which):
    if which=='icons':
        for id,im in zip(' '.join(action_rows).split(),grid(src/'actions.png',8,8)):
            save(im,ROOT/'assets/hud/actions'/f'{id}.png')
    elif which=='cards':
        ids="""ember iron herb splinter flint bark moon
steel moss scorch thorn pierce ash_ward blood
execution soulflare bastion harvest sunblade aegis fate
viper coal barbs buckler droplet focus_mark venom_rune
kindling serrated spiked_guard crimson_seal cobra hellfire razor
fate_edge venomstorm warwall vampire inferno bloodmoon worldbreaker""".split()
        for id,im in zip(ids,grid(src/'cards.png',6,7)):
            save(im.resize((192,192),Image.Resampling.LANCZOS),ROOT/'assets/cards'/f'{id}.png')
    elif which=='trays':
        im=Image.open(src/'trays.png').convert('RGBA')
        boxes=[(0,39,768,473),(768,26,1536,473),(0,542,768,974),(768,520,1536,999)]
        for id,box in zip(['crypt','inferno','forge','final'],boxes):
            save(im.crop(box),ROOT/'assets/dice/trays'/f'{id}.png')
    elif which=='ui':
        im=Image.open(src/'ui.png').convert('RGBA')
        boxes=[(55,0,578,765),(627,20,1250,714),(4,862,628,1122),(637,812,1243,1176)]
        for id,box in zip(['card_base','medallion','button','panel'],boxes):
            save(im.crop(box),ROOT/'assets/hud'/f'{id}.png')
    elif which=='rarity':
        im=Image.open(src/'rarity.png').convert('RGBA')
        boxes=[(178,5,500,468),(607,6,929,467),(1036,5,1352,467),(169,503,508,981),(597,478,939,982),(1011,478,1379,1000)]
        for id,box in zip(['common','uncommon','rare','epic','legendary','mythic'],boxes):
            save(im.crop(box),ROOT/'assets/hud'/f'card_{id}.png')
if __name__=='__main__':
    for x in sys.argv[1:] or ['icons','trays','ui','rarity','cards']: process(x)
