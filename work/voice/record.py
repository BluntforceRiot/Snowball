"""Render the cast locally with Piper, then cut and pitch the takes for the game."""
import json
import sys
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
# Keep the original takes and family-filter indices intact. These extra lines
# play with either voice setting. Use --extra-only to leave the first cast alone.
extra = {
    "idle": [
        "My carrot just grew roots.",
        "We doing this before spring?",
        "I was a puddle when he started.",
        "Somebody wind up Santa.",
        "Hey, I can see tomorrow from here!",
        "Blink twice if you're stuck!",
        "Anybody know a good knock-knock joke?",
        "The lake just froze another inch.",
        "We could grow Christmas trees out here.",
        "My hot cocoa just became a popsicle.",
    ],
    "miss": [
        "That was my favorite part. The missing.",
        "I leaned into that one, too!",
        "Do we clap, or what?",
        "Wrong lane! There's only one!",
        "He missed me! I was waving!",
        "Santa, try it with your eyes open.",
        "Put a cookie on the middle guy.",
        "Was that supposed to scare us?",
        "We're over here, captain!",
        "I flinched for nothing!",
        "I owe the big guy a thank-you card.",
        "Good news! We're all still friends.",
    ],
    "few": [
        "You chipped a little off the top.",
        "Nice try. That's my spare hat.",
        "Hey! I just ironed that scarf!",
        "Did anybody get a breeze?",
        "A squirrel could do that.",
        "Quit picking on the short ones!",
        "Ooh, a free haircut!",
        "You got the decoy!",
    ],
    "many": [
        "My nose is in somebody else's face!",
        "Whose arm is this?",
        "Quick! Count your buttons!",
        "I think I'm wearing two hats.",
        "Well, there goes the carpool.",
        "Everybody find a buddy!",
        "I just saw the inside of my hat.",
        "Somebody put a cone out!",
    ],
    "one": [
        "Where'd the meeting go?",
        "I was hiding behind that guy!",
        "I win! Wait, what do I win?",
        "Nine down. One handsome guy left.",
        "Can I phone a friend?",
        "I'm the emergency backup snowman.",
        "Maybe he thinks I'm a mailbox.",
        "Oh, good. A solo.",
    ],
    "strike": [
        "That's ten hats and no heads!",
        "Put us back in the right order!",
        "I landed in my own footprints!",
        "Who ordered the ground snow?",
        "Tell my scarf I loved it!",
        "I'm a snow angel now!",
        "Is my nose on straight?",
        "Everybody back in the mold!",
    ],
    "spare": [
        "Hey, I thought you said spare me!",
        "That was a very personal throw.",
        "He came back for the leftovers!",
        "Two trips. Just like groceries.",
        "So close to a quiet evening!",
        "I liked the first throw better!",
        "Well, he checked it twice.",
    ],
    "panic": [
        "Scatter!",
        "Hide me!",
        "Oh, fudge!",
        "Not again!",
        "My buttons!",
        "Mom!",
        "Heads up!",
        "Too close!",
        "I quit!",
        "Hold my hat!",
    ],
    "animal": [
        "Hey! No flying in the bowling alley!",
        "That bird owes me a carrot.",
        "Free delivery!",
        "There goes my ride home!",
        "Save me a window seat!",
    ],
    "double": [
        "Did anybody keep the receipt?",
        "He's getting the hang of it. Uh-oh.",
        "We just got back up!",
        "Can we vote him off the lake?",
        "Somebody hide that ball!",
        "I miss when he missed!",
    ],
    "final": [
        "Tenth frame! Nobody sneeze!",
        "Last frame! Think warm thoughts!",
        "This one's for the cookies!",
        "One more frame, then cocoa!",
    ],
    "gutter": [
        "The gutter's full, Santa!",
        "He's cleaning the gutters again!",
        "That one's taking the scenic route.",
        "Right down the middle of the gutter!",
        "Is the gutter worth extra?",
        "Somebody put a drain in there.",
        "I'll give you ten for the splash!",
        "That fish was minding his business!",
    ],
    "turkey": [
        "A turkey? I ordered ham!",
        "Three strikes! Somebody gobble!",
        "Who brought the stuffing?",
        "Gobble, gobble! Now stop!",
    ],
    "ice": [
        "Hey! That ball's made of us!",
        "Is that my cousin in there?",
        "Quit showing off, sparkle pants!",
        "I can see my teeth in that thing!",
        "Who put a disco ball on the ice?",
        "That better not be Uncle Frost!",
    ],
    "medal": [
        "Who's polishing that thing? The elves?",
        "Shiny ball! Same old beard!",
        "He's got a trophy. Act natural!",
        "Hey, champ! Sign my carrot!",
        "Do we get medals for showing up?",
    ],
    "suit": [
        "New coat! Did the old one shrink?",
        "Nice suit! Does it come in snowman?",
        "Hey, fancy pants! Over here!",
        "That coat's got a cookie pocket!",
        "I want a matching scarf!",
        "Did the elves get a raise?",
    ],
    "star": [
        "Hey! I found the North Star!",
        "You've got a star. I've got a stick.",
        "That star would look good on my tree!",
        "Who stuck a star on Santa?",
    ],
    "blingmiss": [
        "All that sparkle for a gutter?",
        "Shiny! And nowhere near us!",
        "Can we get that in slow motion?",
        "Fancy ball. Fancy miss!",
        "Does it come with directions?",
    ],
}

# The same ten snowmen improvise a different set of jokes for each bowler.
cast = {
    "santa_idle": [
        "Hey, Santa! Is that beard regulation?",
        "Take a seat. The sleigh's double parked.",
        "Can we skip to the presents?",
        "He brought the list. Look busy!",
        "Santa! Your belt's on backwards!",
        "Somebody put a bow on the big guy.",
    ],
    "santa_miss": [
        "Santa, check that aim twice!",
        "The chimney's wider, huh?",
        "Did your beard block the view?",
        "That one's on the naughty list!",
        "Ho, ho, how did you miss?",
        "He delivers everywhere but here!",
    ],
    "santa_strike": [
        "Santa just wrapped us up!",
        "How do we get off his list?",
        "He got all ten stockings!",
        "Who gave Santa bowling lessons?",
    ],
    "mrs_idle": [
        "Mrs. Claus! We can explain!",
        "She brought the good mittens!",
        "Who ate her last cookie?",
        "Those glasses can see through snow!",
        "Mrs. Claus, we were just leaving!",
        "If she asks, Santa did it.",
    ],
    "mrs_miss": [
        "Mrs. Claus, those are reading glasses!",
        "I think she let us win.",
        "Quick! Hide her spare glasses!",
        "Mrs. Claus, the lane's over here!",
        "Who put flour on her glasses?",
        "She missed! Don't tell Santa!",
    ],
    "mrs_strike": [
        "Mrs. Claus means business!",
        "So that's who taught Santa!",
        "We're all on her cookie sheet!",
        "She rolled us flat!",
    ],
    "rudolph_idle": [
        "Hey, Rudolph! That's my carrot!",
        "Who let a deer on the ice?",
        "Can we hang lights on those?",
        "Rudolph! No grazing on the lane!",
        "Can we dim that nose a little?",
        "He's looking at my nose again.",
    ],
    "rudolph_miss": [
        "Oh deer! Not even close!",
        "Try it with the other hoof!",
        "Rudolph, your blinker's still on!",
        "My carrot lives another day!",
        "Hey, Rudolph! Follow the tracks!",
        "Your nose points the other way!",
    ],
    "rudolph_strike": [
        "We just got stampeded!",
        "Rudolph got all ten carrots!",
        "I saw antlers. Then stars.",
        "Is that legal with hooves?",
    ],
}

actors = [(3, 1.31), (6, 1.18), (0, 1.11), (7, 1.48), (2, 1.2), (5, 1.23)]
folder = Path('../Snowball/audio/voices')
folder.mkdir(parents=True,exist_ok=True)
model = PiperVoice.load("en_US-libritts_r-medium.onnx")
count=0
for original,bank in [(True,script),(False,extra),(False,cast)]:
    for kind,lines in bank.items():
        offset=0 if original else len(script.get(kind,[]))
        if not original:
            script.setdefault(kind,[]).extend(lines)
        for i,line in enumerate(lines,offset):
            if original and "--extra-only" in sys.argv:
                continue
            if bank is not cast and "--cast-only" in sys.argv:
                continue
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

