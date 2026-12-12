"""Render the cast locally with Piper, then cut and pitch the takes for the game."""
import json
import wave
from pathlib import Path

import numpy as np
from piper_tts import PiperVoice, SynthesisConfig

# Short, interruptible calls are mixed with separate impact and skidding sounds.
script = {
    "idle": [
        "Hey, Santa! Your beard's in the way!",
        "Take your time. We melt in April.",
        "Did he fall asleep standing up?",
        "Hey! Quit checking your list!",
        "Five bucks says he hits the lighthouse.",
        "If he asks, we're a snowbank.",
        "We could finish a whole pasty by now.",
        "I packed a lunch. You guys want some?",
        "Is he still lining it up?",
        "You got a permit for that beard?",
        "He sees you when you're bowling!",
        "Anybody else smell wet mittens?",
    ],
    "miss": [
        "You couldn't hit a snowbank in January!",
        "Hell of a shot. Wrong lake!",
        "Ho, ho, holy crap, that was bad!",
        "Try the other hand!",
        "Nice gutter, big guy.",
        "Was that a practice throw?",
        "Buddy, we're standing right here!",
        "You bowl like a wet sock.",
        "Better ask for lessons this year!",
        "That one's headed for Canada!",
        "Well, that was embarrassing.",
        "You missed ten guys in matching hats!",
    ],
    "few": [
        "Barely a flurry!",
        "You just nicked my cousin!",
        "That the best you got, big red?",
        "I felt a little breeze.",
        "Somebody get this man some bumpers!",
        "I'm shaking in my imaginary boots!",
        "I get hit harder by lake effect.",
        "One more like that, and we're safe!",
    ],
    "many": [
        "Hey! That was my good side!",
        "I'm still here, you big ham!",
        "I think I swallowed a button!",
        "Has anybody seen my butt?",
        "Nobody move! He hunts by sound.",
        "Send in the plow!",
        "My scarf is on backwards!",
        "I can see my house from here!",
    ],
    "one": [
        "Just you and me, whiskers!",
        "I feel incredibly exposed.",
        "Guys? Guys?",
        "You gotta go through me!",
    ],
    "strike": [
        "What the hell just happened?",
        "We're gonna need more carrots.",
        "Some assembly required!",
        "I think that's my head over there!",
        "There goes the neighborhood!",
        "Ouch! Right in the snowballs!",
    ],
    "spare": [
        "So much for plan B!",
        "Clean up on Lake Superior!",
        "Put me back together, would ya?",
        "My insurance is gonna love this!",
    ],
    "panic": [
        "Oh, crap!",
        "Duck!",
        "Save yourselves!",
        "Not the face!",
        "Look out!",
        "My nose!",
        "Oh no!",
        "Incoming!",
    ],
    "animal": [
        "Hey! That's my lunch!",
        "Somebody grab that carrot!",
        "Stop that bird!",
    ],
    "double": ["Somebody unplug this guy!", "He did it again!", "That's it. I'm moving to Florida!"],
    "final": ["Last chance, Santa!", "Make this one count, big guy!"],
}
actors = [(3, 1.31), (6, 1.18), (0, 1.11), (7, 1.48), (2, 1.2), (5, 1.23)]
folder = Path('../Snowball/audio/voices')
folder.mkdir(parents=True,exist_ok=True)
model = PiperVoice.load("en_US-libritts_r-medium.onnx")
count=0
for kind,lines in script.items():
    for i,line in enumerate(lines):
        actor, speed = actors[(i + count) % len(actors)]
        config=SynthesisConfig(speaker_id=actor, length_scale=1.08,noise_scale=.58,noise_w_scale=.55)
        speech=line.replace("pasty ", "pass tee ").replace("B!", "Bee!")
        out=np.concatenate([chunk.audio_float_array for chunk in model.synthesize(speech,syn_config=config)])
        start,end=np.flatnonzero(np.abs(out)>0.012)[[0,-1]]
        out=out[max(0,start-580):end+1800]
        x=np.arange(len(out))
        rate=speed*(1.09 if kind=="panic" else 1.)
        curved=np.cumsum(rate*(1.0+0.018*np.sin(x*29/22050)))
        take=np.interp(curved[curved<len(out)],x,out)
        take=np.tanh(take*1.7)
        take*=min(.91/np.max(np.abs(take)),.18/np.sqrt(np.mean(take**2)))
        take[-150:]*=np.linspace(1.,0.,150)
        with wave.open(str(folder/f"{kind}{i}.wav"),'wb') as output:
            output.setparams((1,2,22050,0,'NONE','not compressed'))
            output.writeframes((take*32760).astype('<i2').tobytes())
        print(kind,i,round(len(take)/22050,2),flush=True)
    count+=len(lines)+1
Path('../Snowball/audio/lines.json').write_text(json.dumps(script,indent=2))

