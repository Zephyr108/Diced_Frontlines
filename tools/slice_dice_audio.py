"""Trim the six generated material SFX from the source atlas (no synthesis)."""
from pathlib import Path
import wave, numpy as np
root=Path(__file__).resolve().parents[1]
src=root/'art_sources/audio/dice_materials.wav'
with wave.open(str(src)) as w:
    rate=w.getframerate()
    a=np.frombuffer(w.readframes(w.getnframes()),dtype='<i2').reshape(-1,w.getnchannels())
for i,name in enumerate(['metal','stone','bone','crystal','obsidian','maximum']):
    x=a[rate*i*2:rate*i*2+rate].astype(float)
    # Normalize each clip and short fades to avoid clicks, preserve source material.
    peak=max(1,np.max(np.abs(x)));x*=min(16,19000/peak)
    fade=int(rate*.012);x[:fade]*=np.linspace(0,1,fade)[:,None];x[-fade:]*=np.linspace(1,0,fade)[:,None]
    with wave.open(str(root/'assets/audio'/('dice_'+name+'.wav')),'wb') as w:
        w.setparams((x.shape[1],2,rate,0,'NONE','not compressed'));w.writeframes(x.clip(-32768,32767).astype('<i2').tobytes())
