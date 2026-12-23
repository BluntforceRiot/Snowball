[![Snowball — Santa bowls on Lake Superior under the northern lights](docs/downloads/images/snowball.png)](https://bluntforceriot.github.io/Snowball/downloads/)

# Snowball

**[Play free in your browser](https://bluntforceriot.github.io/Snowball/)** · **[Download Snowball](https://bluntforceriot.github.io/Snowball/downloads/)** · [Watch 34 seconds with sound](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/Snowball-Gameplay-60fps.mp4) · [Player guide](Snowball-Guide.md)

> “Take your time. We melt in April.”

Santa brought his sled to the Keweenaw. Ten snowmen brought opinions about his bowling. Line up a shot on the ice, listen for the heckling and keep an eye on the hare.

Snowball is a free, independent holiday bowling game inspired by the old *Elf Bowling*. Play ten frames on a frozen stretch of Lake Superior. Your personal bests and settings stay on your device. You choose whether to share a score.

## Get the game

| Platform | Download and play |
| --- | --- |
| Windows x64 | **[Game and launcher ZIP](https://github.com/BluntforceRiot/Snowball/releases/download/v1.3.1/Snowball-Windows.zip)** · Choose **Extract All**, then open `Snowball Launcher.exe`. The [standalone game](https://github.com/BluntforceRiot/Snowball/releases/download/v1.3.1/Snowball.exe) also runs by itself. |
| Debian x86-64 | **[Debian package](https://github.com/BluntforceRiot/Snowball/releases/download/v1.3.1/snowball-bowling_1.3.1-1_amd64.deb)** · Install and open Snowball from Games. |
| Linux x86-64 | **[Portable game](https://github.com/BluntforceRiot/Snowball/releases/download/v1.3.1/Snowball.x86_64)** · Mark the file executable and open it. |
| Phones, tablets and browsers | **[Open the game](https://bluntforceriot.github.io/Snowball/)** · Play upright or sideways. Tap the corners icon for full screen. |

**On a phone** you can rotate in the middle of a game. The lane, scorecard and menus follow you. Open **Full screen** from Settings or Pause. If Safari shows instructions, use **Share → Add to Home Screen** and launch from the icon. [See the phone layout](https://github.com/BluntforceRiot/Snowball/releases/download/v1.3.1/Snowball-Mobile.png) · [iPhone and iPad setup](Snowball-Guide.md#put-snowball-on-an-iphone-or-ipad)

The Windows downloads are unsigned. Choose **Compatibility mode** in the launcher if the normal graphics mode won’t open. We tested the Windows build under Wine and touch and offline play in Linux WebKit. Physical Windows PCs, iPhones and iPads remain untested.

The web game starts with **Family voices** enabled. On desktop, turn it on in Settings for milder jokes and captions. [All release files and checksums](https://github.com/BluntforceRiot/Snowball/releases/tag/v1.3.1) · [Cover art and screenshots](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/Snowball-Press-Kit.zip)

## The bowler’s locker

Choose **Locker** to bowl as Santa or Mrs. Claus. Score **251 or higher** on Normal or Hard to bring Rudolph and his glowing antlers to the lake. Existing personal bests count. The snowmen have 172 new lines, including 48 just for the three bowlers. Look closely at the bowling hand, too. The finger holes appear as the ball rolls out of the glove.

Unlock Glacier at 100, Evergreen at 150, Aurora at 200, Midnight at 250 and Polar Crown at 300. The suits work on all three bowlers.

Gold, silver and bronze balls follow the current top three on each difficulty. Hold two spots in the overall top three with one nickname to earn diamond ice. When a player passes you, a keepsake star on your back remembers your best former finish. Keep playing from the same save to keep your stars.

[Watch Rudolph bowl a strike with the ice ball](https://github.com/BluntforceRiot/Snowball/releases/download/v1.3.0/Snowball-Locker.mp4) · [How rewards work](Snowball-Guide.md#the-locker)

## World leaderboard

Once the last snowman falls (or dodges), choose **Yes, enter name** to see where you rank. Enter a first name or nickname of up to 12 letters and select **Post score**. Choose **No thanks** or **Play again** to keep that game private.

[Check the standings](https://snowball-scoreboard.landslidedefeater.chatgpt.site/) in your browser or open **Leaderboard** in the game. See everyone together or switch to **Normal** or **Hard**. Equal scores share a rank. The game keeps the highest score you post under each name and mode on that device. Use **Your scores** to remove a post.

The [player guide](Snowball-Guide.md#sharing-a-score) covers privacy and shared devices. The [leaderboard source](leaderboard/) includes the ranking logic, database schema and local tests.

## First frame

[![Santa lining up a shot with the timing marker and hand controls visible](docs/downloads/images/lane.jpg)](https://bluntforceriot.github.io/Snowball/)

Wait for the gold marker to cross your target. Press **Space** or tap **Roll**. Switch hands with **H**. Use **Q**, **W** or **E** to choose a left hook, straight ball or right hook. Tap the pin map or press **C** for a closer look.

**Normal** shows the ball’s path. **Hard** hides it and adds small variations, with an occasional wild release or early hook. Both modes use ten-pin scoring, including bonus balls in the final frame.

| The ride in | “Not the face!” | One left for the spare |
| :---: | :---: | :---: |
| [![Santa arriving by snowmobile](docs/downloads/images/arrival.jpg)](docs/downloads/images/arrival.jpg) | [![The ball bearing down on ten snowmen](docs/downloads/images/incoming.jpg)](docs/downloads/images/incoming.jpg) | [![A lone snowman in an orange scarf](docs/downloads/images/nine.jpg)](docs/downloads/images/nine.jpg) |

A glancing blow can leave a corner snowman standing. The marker changes speed slightly on each fresh rack and holds that pace for the spare. The [player guide](Snowball-Guide.md) covers graphics presets, offline play and test results.

## Remember Elf Bowling?

[Download the original 1999 Windows ZIP](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/Elf-Bowling_Win_EN.zip) · [Check its SHA-256](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/SHA256SUMS-Extras.txt)

*Elf Bowling* © 1999 NVision Design, Inc. Its title screen says “Distribute freely without modification.” This separate archive is unchanged. Compatibility with modern systems varies. Snowball runs independently and has no affiliation with NVision Design.

## Desktop and web builds

Import `work/Snowball/project.godot` in Godot 4.8 stable to run the game. All game assets and finished audio are included.

Install Godot’s matching 4.8 stable export templates. With the editor binary on PATH as `godot`, open a terminal in the directory containing this file.

```sh
mkdir -p work/export/native work/export/web outputs
godot --headless --path work/Snowball --import
godot --headless --path work/Snowball --export-release Linux
godot --headless --path work/Snowball --export-release Windows
godot --headless --path work/Snowball --export-release Web
python3 work/qa/webpack.py work/export/web work/pages/Snowball
```

`webpack.py` compresses the engine, generates the self-contained offline cache and keeps the files small enough for GitHub’s browser uploader. Serve the entire `work/pages/Snowball` directory over HTTPS or use `python3 -m http.server 8777 --bind 127.0.0.1 --directory work/pages` locally and visit `http://127.0.0.1:8777/Snowball/`.

The checked-in `docs/` folder is the GitHub Pages build. Refresh the playable files with `python3 work/qa/webpack.py work/export/web docs`. Preserve the separate `docs/downloads/` directory for the download page, cover art and screenshots. The offline game cache excludes that directory and the leaderboard. The official board accepts web requests from the published game origin. For a fork, see the [local API setup](leaderboard/README.md).

For the optional [Windows launcher](launcher/windows/README.md), build with MinGW-w64 and run `python3 launcher/windows/package.py` after exporting the game.

The desktop builds embed the game pack. On Debian, copy `work/export/native/Snowball.x86_64` into `outputs` and run `python3 work/qa/package_linux.py` with dpkg-deb and desktop-file-utils installed. Adding `--menu` installs the current user’s copy as well.

## Verification

```sh
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --headless --path work/Snowball --script ../qa/banter.gd
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --headless --path work/Snowball --script ../qa/bowlers.gd
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --headless --path work/Snowball --script ../qa/physics.gd
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --headless --path work/Snowball --script ../qa/full.gd
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --headless --path work/Snowball --script ../qa/balance.gd
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --path work/Snowball --resolution 1920x1080 --disable-vsync --script ../qa/bench.gd
```

The balance test rolls 493 positions per hand and shot type. It checks mirrored leaves, single-pin pickups, and the width of the strike window. It also models different amounts of timing error over a twelve-strike game. The timing model runs only in the test.

With an active display, run `SNOWBALL_TEST_DIR="$(mktemp -d)" godot --path work/Snowball --audio-driver Dummy --script ../qa/mobile.gd` to capture the menus, lane and locker at eight sizes. The test checks that each button is reachable, sits inside the safe area and has no overlapping target.

To exercise touch controls and offline loading, install Python Playwright with its WebKit runtime. Run `python3 work/qa/tablet.py webkit` against the local server above. Set `SNOWBALL_URL` to test a deployed copy. Captures go to `work/qa/`.

The test variable prevents writes to player preferences and scores. The scripted game tests use the same sweep, launch, pin collision and scoring code as play. The renderer test needs an active graphics session. The 4K stills use an offscreen viewport in `capture.gd`. The video uses `preview_match.gd` and Godot’s fixed-step movie writer at 60 fps. The recording project used a 1920 × 1080 window override. Movie capture speed depends on the video encoder and differs from the live frame rate.

## Materials and audio

`work/qa/art-prompts.txt` records the prompts for three generated textures. `assets/riot.png` is the reference used for the snowmobile’s side graphics. The other geometry and materials are defined in the game scripts and shaders. Arctic Cat and Riot belong to their respective owners. This independent game is unaffiliated with the manufacturer.

The audio regeneration scripts in `work/voice` are optional. To regenerate the original score and effects, run `effects.py` and `motor.py` from the top-level directory using Python with NumPy, SciPy and FFmpeg. Dialogue generation used the Piper voice model en_US-libritts_r-medium with its matching JSON metadata in `work/voice`, and the Python API imported in `record.py`. Run that one script with `work/voice` as the current directory. Voice model weights are separate. Details and attribution are in the game’s licenses folder.

See the [credits and third-party notices](work/Snowball/licenses/ACKNOWLEDGMENTS.txt) and [font licenses](work/Snowball/assets/type/).
