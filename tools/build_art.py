"""Mechanical game-asset conversion from original generated atlases.
No runtime Python dependency. Re-running overwrites the generated starter pack;
back up custom replacement artwork before running this script.
"""
from pathlib import Path
from PIL import Image, ImageEnhance
import numpy as np
from scipy import ndimage
import math, shutil, re

ROOT=Path(__file__).resolve().parents[1]
A=ROOT/'assets'; SRC=ROOT/'art_sources'
NN=Image.Resampling.NEAREST
HEROES='warrior mage rogue barb monk paladin ranger necromancer'.split()
ENEMIES='skeleton ghoul wraith gravekeeper lich imp hellion succubus ash_knight infernal_overlord iron_golem steam_warden mecha_colossus forge_guardian mechanical_titan fatebreaker'.split()
CARDS='ember iron herb splinter flint bark moon steel moss scorch thorn pierce ash_ward blood execution soulflare bastion harvest sunblade aegis fate viper coal barbs buckler droplet focus_mark venom_rune kindling serrated spiked_guard crimson_seal cobra hellfire razor fate_edge venomstorm warwall vampire inferno bloodmoon worldbreaker'.split()
RELICS='fang blade_charm stone turtle rune crown heartstone bloodstone coin tome cursed_blade cursed_shell cursed_heart cursed_coin venom_fang cinder_core razor_hook blood_amulet phoenix gambler_coin hourglass cursed_mirror guardian_crest fate_prism'.split()
ITEMS='sword shield staff potion heart artifact'.split()
EVENTS='altar reliquary forge_event spring purifier cache oracle gambler mirror crypt_statue crypt_merchant inferno_forge lava_bridge forge_machine forge_cache merchant'.split()
DICE=[4,6,8,9,10,11,12,13,14,15,16,17,18,20,24,100]
SKINS=['default','ember','ivory','violet','obsidian','aurora','jade','crimson','storm']
POSES=['idle','attack','defend','hurt','special','death']
def save(im,path):
    path=A/path;path.parent.mkdir(parents=True,exist_ok=True)
    im.save(path,optimize=True)
def grid(source,cols,rows,margin=0):
    im=Image.open(SRC/(source+'.png'))
    w,h=im.size
    for i in range(cols*rows):
        c,r=i%cols,i//cols
        x0,x1=round(w*c/cols),round(w*(c+1)/cols)
        y0,y1=round(h*r/rows),round(h*(r+1)/rows)
        yield im.crop((x0+margin,y0+margin,x1-margin,y1-margin))
def crop_subject(tile,threshold=42):
    ar=np.array(tile.convert('RGBA'))
    alpha=ar[:,:,3];mask=alpha>max(70,threshold)
    # Keep main subject and substantial disconnected details; remove slivers
    # from neighboring cells and extremely low-alpha residue.
    labels,n=ndimage.label(mask)
    if n:
        sizes=np.bincount(labels.ravel());sizes[0]=0
        main=int(sizes.argmax());keep=np.zeros(n+1,dtype=bool);keep[main]=True
        border=set(np.concatenate((labels[0],labels[-1],labels[:,0],labels[:,-1])).tolist())
        for k,size in enumerate(sizes):
            if k and k!=main and k not in border and size>=max(18,sizes[main]*.012): keep[k]=True
        allowed=ndimage.binary_dilation(keep[labels],iterations=2)
        alpha=np.where(allowed,alpha,0)
    alpha=np.where(alpha<threshold,0,np.minimum(255,alpha.astype(np.uint16)*255//248)).astype(np.uint8)
    ar[:,:,3]=alpha
    im=Image.fromarray(ar)
    bb=im.getbbox()
    return im.crop(bb) if bb else im
def normalize(tile,size=192,bottom=True,threshold=42):
    im=crop_subject(tile,threshold)
    maxw=size-9;maxh=size-9
    scale=min(maxw/im.width,maxh/im.height)
    im=im.resize((max(1,round(im.width*scale)),max(1,round(im.height*scale))),NN)
    canvas=Image.new('RGBA',(size,size))
    canvas.alpha_composite(im,((size-im.width)//2,size-5-im.height if bottom else (size-im.height)//2))
    return canvas
def pose_atlas(sheet,ids,cols,rows):
    return {i:normalize(t,threshold=125 if sheet=='heroes_attack' else 42) for i,t in zip(ids,grid(sheet,cols,rows,1))}
def fit_frame(im,sx=1.,sy=1.,rot=0.,dx=0,dy=0,brightness=1.,opacity=1.,bottom=187):
    # Anchor feet consistently and animate through pixel-sampled keyframes.
    raw=im.crop(im.getbbox()) if im.getbbox() else im
    if sx!=1 or sy!=1:
        raw=raw.resize((max(1,round(raw.width*sx)),max(1,round(raw.height*sy))),NN)
    if rot:
        raw=raw.rotate(rot,NN,expand=True)
    if raw.width>192 or raw.height>192:
        f=min(192/raw.width,192/raw.height);raw=raw.resize((max(1,int(raw.width*f)),max(1,int(raw.height*f))),NN)
    if brightness!=1:
        alpha=raw.getchannel('A');raw=ImageEnhance.Brightness(raw).enhance(brightness);raw.putalpha(alpha)
    if opacity!=1:
        raw.putalpha(raw.getchannel('A').point(lambda p:int(p*opacity)))
    canvas=Image.new('RGBA',(192,192))
    x=max(0,min(192-raw.width,(192-raw.width)//2+dx));y=max(0,min(192-raw.height,bottom-raw.height+dy))
    canvas.alpha_composite(raw,(x,y))
    return canvas
def phase_tint(im,phase):
    # Prototype art variants retain identity; the engine adds an animated phase aura.
    ar=np.array(im).astype(np.float32)
    rgb=ar[:,:,:3];lum=(rgb[:,:,0]*.299+rgb[:,:,1]*.587+rgb[:,:,2]*.114)/255
    col=np.array([1.00,.38,.16] if phase==2 else [.72,.39,1.00])
    adjusted=rgb*.70+lum[:,:,None]*255*col[None,None,:]*.52
    ar[:,:,:3]=np.clip(adjusted,0,255)
    return Image.fromarray(ar.astype(np.uint8),'RGBA')
def make_sheet(base,attack,guard,special,direction,phase=1):
    if phase>1:base,attack,guard,special=(phase_tint(f,phase) for f in (base,attack,guard,special))
    right=direction
    # Attack and defense variants are separate generated poses when provided.
    frames=[
      [base,fit_frame(base,1.012,.988,dy=1),fit_frame(base,.99,1.01,dy=-1),fit_frame(base,1.008,.995)],
      [fit_frame(base,.98,.98,rot=4*right,dx=-3*right),fit_frame(attack,1,1,dx=3*right),fit_frame(attack,1.02,.985,dx=4*right),fit_frame(base,1,1,dx=1*right)],
      [fit_frame(guard,1,.97,dx=-1*right),fit_frame(guard,1.01,.92,dx=-2*right),fit_frame(guard,.99,.97),fit_frame(guard,1,1)],
      [fit_frame(base,.97,.99,rot=7*right,dx=-5*right,brightness=1.48),fit_frame(base,.95,.94,rot=10*right,dx=-7*right),fit_frame(base,1,.99,rot=3*right),base],
      [fit_frame(base,1,1.02,brightness=1.18),fit_frame(special,.995,1.02,brightness=1.14),fit_frame(special,1.02,.99),fit_frame(special,.97,1.0,brightness=.94)],
      [fit_frame(base,.96,.96,rot=12*right,opacity=.98),fit_frame(base,.88,.90,rot=38*right,opacity=.90),fit_frame(base,.82,.83,rot=68*right,opacity=.75),fit_frame(base,.72,.72,rot=90*right,opacity=.5)]
    ]
    sheet=Image.new('RGBA',(768,1152))
    for row,seq in enumerate(frames):
        for col,im in enumerate(seq):sheet.alpha_composite(im,(col*192,row*192))
    return sheet
def sprites(group,ids,cols,rows,direction):
    base=pose_atlas(group,ids,cols,rows)
    variants={}
    for v in ['attack','guard','special']:
        src=group+'_'+v
        variants[v]=pose_atlas(src,ids,cols,rows) if (SRC/(src+'.png')).exists() else {}
    folder='characters' if group=='heroes' else 'enemies'
    for i in ids:
        b=base[i]
        attack=variants['attack'].get(i,fit_frame(b,1.02,.97,rot=-12*direction,dx=4*direction))
        special=variants['special'].get(i,fit_frame(attack,1.04,1.02,brightness=1.25))
        guard=variants['guard'].get(i,special if group=='enemies' and i in ('gravekeeper','ash_knight','iron_golem','forge_guardian','mechanical_titan') else fit_frame(b,1.02,.92,rot=5*direction))
        save(b,f'{folder}/{i}.png')
        if group=='heroes':
            # Distinct large portrait crop from the same original silhouette.
            bbo=b.getbbox();x0,y0,x1,y1=bbo
            crop=b.crop((x0,y0,x1,min(y1,y0+round((y1-y0)*.68))))
            scale=min(128/crop.width,128/crop.height)
            crop=crop.resize((max(1,round(crop.width*scale)),max(1,round(crop.height*scale))),NN)
            portrait=Image.new('RGBA',(128,128));portrait.alpha_composite(crop,((128-crop.width)//2,(128-crop.height)//2))
            save(portrait,f'characters/portraits/{i}.png')
        save(make_sheet(b,attack,guard,special,direction),f'{folder}/{i}_sheet.png')
        # Separate poses are handy for modders/replacements.
        save(attack,f'{folder}/{i}_attack.png');save(guard,f'{folder}/{i}_defend.png');save(special,f'{folder}/{i}_special.png')
        if group=='enemies' and i in ['lich','infernal_overlord','mechanical_titan','fatebreaker']:
            for phase in range(2,4 if i=='fatebreaker' else 3):
                phase_base=special if phase==2 else attack
                save(phase_tint(phase_base,phase),f'{folder}/{i}_phase{phase}.png')
                save(make_sheet(phase_base,attack,guard,special,direction,phase),f'{folder}/{i}_phase{phase}_sheet.png')
    return base
def copy_asset(src,dst):
    shutil.copyfile(A/src,A/dst)
def skins(im,skin):
    if skin=='default': return im
    # Preserve the individual die geometry, vary the face material not merely the border color.
    ar=np.array(im).astype(np.float32);rgb=ar[:,:,:3];l=(rgb[:,:,0]*.299+rgb[:,:,1]*.587+rgb[:,:,2]*.114)/255
    y,x=np.indices(l.shape);u=x/128;v=y/128
    colors={
      'ember':([.34,.075,.025],[1,.54,.12]),
      'ivory':([.40,.36,.25],[.98,.93,.72]),
      'violet':([.14,.06,.27],[.78,.44,1]),
      'obsidian':([.022,.035,.065],[.40,.64,.83]),
      'aurora':([.025,.22,.24],[.31,.98,.71]),
      'jade':([.025,.18,.07],[.51,.91,.39]),
      'crimson':([.25,.025,.07],[1,.34,.43]),
      'storm':([.035,.10,.26],[.55,.82,1])}
    lo,hi=map(np.array,colors[skin])
    f=np.clip(l*1.12,.0,1.0)
    pattern=np.zeros_like(l)
    if skin=='ember':pattern=(np.abs(np.sin(u*19+np.sin(v*18)*2))<.075)*.20
    elif skin=='ivory':pattern=(np.sin(v*45+u*8)+1)*.025
    elif skin=='violet':pattern=((np.sin(u*71)*np.sin(v*83))>.9)*.13
    elif skin=='obsidian':pattern=(np.abs(np.sin(u*28-v*21))<.07)*.12
    elif skin=='aurora':pattern=(np.sin(v*12+np.sin(u*6)*2)+1)*.10
    elif skin=='jade':pattern=(np.abs(np.sin(u*18+v*19+np.sin(u*23)))<.10)*.13
    elif skin=='crimson':pattern=(np.abs(np.sin((u+v)*24))<.09)*.15
    elif skin=='storm':pattern=(np.abs(np.sin(u*34+np.sin(v*28)*1.5))<.075)*.22
    f=np.clip(f+pattern*(1-l),0,1)
    ar[:,:,:3]=np.clip((lo[None,None,:]+(hi-lo)[None,None,:]*f[:,:,None])*255,0,255)
    return Image.fromarray(ar.astype(np.uint8),'RGBA')
def main():
    hero=sprites('heroes',HEROES,4,2,1);enemy=sprites('enemies',ENEMIES,4,4,-1)
    # Summoned servant: distinct spectral treatment of the skeleton.
    servant=phase_tint(enemy['skeleton'].transpose(Image.Transpose.FLIP_LEFT_RIGHT),3)
    save(servant,'characters/servant.png');save(make_sheet(servant,servant,servant,servant,1),'characters/servant_sheet.png')
    for id,t in zip(CARDS,grid('cards',7,6,3)):save(t.convert('RGB').resize((192,192),NN),f'cards/{id}.png')
    ids=[('trinkets',i) for i in RELICS]+[('items',i) for i in ITEMS]+[('packs','sealed_pack')]+[('ui',i) for i in ['treasure','gold','skull','swords','portal']]
    for (folder,id),t in zip(ids,grid('relics',6,6,1)):save(normalize(t,128,False),f'{folder}/{id}.png')
    for id,t in zip(EVENTS,grid('events',4,4,2)):save(t.convert('RGB').resize((300,300),NN),f'events/{id}.png')
    for id,t in zip(['crypt','inferno','forge','final'],grid('arenas',2,2,2)):
        t=t.convert('RGB');save(t,f'backgrounds/{id}.png')
        floor=t.crop((0,int(t.height*.82),t.width,t.height)).convert('RGBA')
        ar=np.array(floor);ar[:,:,3]=np.repeat(np.clip((np.arange(floor.height)-3)*255/max(1,floor.height*.55),0,255).astype(np.uint8)[:,None],floor.width,axis=1)
        save(Image.fromarray(ar),f'backgrounds/{id}_foreground.png')
    for id,t in zip(['map_crypt','map_inferno','map_forge','menu'],grid('maps',2,2,2)):save(t.convert('RGB'),f'backgrounds/{id}.png')
    copy_asset('events/merchant.png','backgrounds/shop.png')
    for d,t in zip(DICE,grid('dice',4,4,2)):
        base=normalize(t,128,False)
        save(base,f'dice/d{d}.png')
        save(skins(base,'crimson'),f'dice/enemies/d{d}.png')
        for skin in SKINS:
            save(skins(base,skin),f'dice/skins/{skin}/d{d}.png')
    sources={
      'action_attack':'items/sword.png','action_defend':'items/shield.png','action_break':'ui/swords.png','action_skill':'items/staff.png',
      'intent_attack':'items/sword.png','intent_heavy':'ui/swords.png','intent_special':'trinkets/fate_prism.png','intent_guard':'items/shield.png','intent_heal':'items/potion.png','intent_buff':'trinkets/rune.png','intent_charge':'trinkets/cinder_core.png','intent_wait':'trinkets/hourglass.png','intent_stun':'trinkets/cursed_mirror.png',
      'status_poison':'trinkets/venom_fang.png','status_burn':'trinkets/cinder_core.png','status_bleed':'trinkets/blood_amulet.png','status_stun':'trinkets/cursed_mirror.png','status_weakness':'trinkets/cursed_shell.png','status_vulnerability':'trinkets/razor_hook.png','status_freeze':'cards/moon.png',
      'map_battle':'ui/swords.png','map_multi':'items/sword.png','map_shop':'ui/gold.png','map_elite':'ui/skull.png','map_boss':'trinkets/crown.png','map_event':'trinkets/cursed_mirror.png','map_rest':'items/potion.png','map_treasure':'ui/treasure.png',
      'hp':'trinkets/heartstone.png','maxhp':'items/heart.png','atk':'items/sword.png','def':'items/shield.png','power':'items/staff.png','heal':'items/potion.png','strength':'items/sword.png','vitality':'trinkets/heartstone.png','guard':'items/shield.png','focus':'items/staff.png','fortune':'ui/gold.png'
    }
    for id,src in sources.items():copy_asset(src,f'ui/{id}.png')
    # Reward icons: stable per skill path with effect/family-derived starter artwork.
    for id in re.findall(r'f\("([a-z_]+)"', (ROOT/'game/data/actions.lua').read_text()):
        line=next((ln for ln in (ROOT/'game/data/actions.lua').read_text().splitlines() if f'f("{id}"' in ln),'')
        part=line.split(f'f("{id}"',1)[-1].split('f("',1)[0]
        src= 'status_freeze' if 'freeze=' in part else 'status_poison' if 'poison=' in part else 'status_burn' if 'burn=' in part else 'status_bleed' if 'bleed=' in part else 'intent_heal' if 'heal=' in part else 'intent_guard' if 'shield' in id or 'guard' in id or 'wall' in id else 'action_skill'
        copy_asset(f'ui/{src}.png',f'ui/{id}.png')
    print('Generated PNG count:', len(list(A.rglob('*.png'))))
if __name__=='__main__':main()
