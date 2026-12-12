# Snowball

**[Play in your browser](https://bluntforceriot.github.io/Snowball/)** · [Downloads](https://github.com/BluntforceRiot/Snowball/releases/latest) · [Controls and iPad setup](Snowball-Guide.md) · [Gameplay with sound](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/Snowball-Gameplay-60fps.mp4)

Ten snowmen have a lot to say about Santa’s bowling. Take them on beneath the northern lights on a frozen stretch of Lake Superior. Keep an eye out for the hare.

[![Santa lines up a shot against ten snowmen on the frozen lane](media/lane.png)](https://bluntforceriot.github.io/Snowball/)

## First frame

Wait for the gold marker to cross your target. Press **Space** or tap **Roll** to lock your shot. Switch hands with **H**. Choose a left hook, straight shot or right hook with **Q**, **W** or **E**. Tap the pin map or press **C** for a closer look.

**New in 1.1** — Watch the marker on each fresh rack. The pace changes slightly, then stays steady for a spare attempt. A glancing blow can leave a corner snowman standing. Line up the dotted path with the survivors and finish the frame.

**Standard** shows the ball’s path. **Hard** hides it and adds small variations, with an occasional wild release or early hook. Both modes use ten-pin scoring, including bonus balls in the final frame.

| Platform | Start playing |
| --- | --- |
| iPad, tablet or desktop browser | [Launch Snowball](https://bluntforceriot.github.io/Snowball/) in landscape. Use Safari’s **Add to Home Screen** on iPad. |
| Windows x64 | [Download Snowball.exe](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/Snowball.exe) |
| Debian x86-64 | [Download the Debian package](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/snowball-bowling_1.1.0_amd64.deb) |
| Linux x86-64 | [Download the portable game](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/Snowball.x86_64) and mark it executable. |

The web game starts with **Family voices** enabled. On desktop, turn it on in Settings to filter the rougher jokes and captions. Scores and settings stay on the device. The [player guide](Snowball-Guide.md) includes graphics presets, offline play and test results.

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

The checked-in `docs/` folder is the GitHub Pages build. Serve it directly for a preview or replace it with the contents of a fresh `work/pages/Snowball` build, including `.nojekyll`.

The desktop builds embed the game pack. On Debian, copy `work/export/native/Snowball.x86_64` into `outputs` and run `python3 work/qa/package_linux.py` with dpkg-deb and desktop-file-utils installed. Adding `--menu` installs the current user’s copy as well.

## Verification

```sh
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --headless --path work/Snowball --script ../qa/physics.gd
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --headless --path work/Snowball --script ../qa/full.gd
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --headless --path work/Snowball --script ../qa/balance.gd
SNOWBALL_TEST_DIR="$PWD/work/qa" godot --path work/Snowball --resolution 1920x1080 --disable-vsync --script ../qa/bench.gd
```

The balance test rolls 493 positions per hand and shot type. It checks mirrored leaves, single-pin pickups, and the width of the strike window. It also models different amounts of timing error over a twelve-strike game. The timing model runs only in the test.

To exercise touch controls and offline loading, install Python Playwright with its WebKit runtime. Run `python3 work/qa/tablet.py webkit` against the local server above. Set `SNOWBALL_URL` to test a deployed copy. Captures go to `work/qa/`.

The test variable prevents writes to player preferences and scores. The scripted game tests use the same sweep, launch, pin collision and scoring code as play. The renderer test needs an active graphics session. The 4K stills use an offscreen viewport in `capture.gd`. The video uses `preview_match.gd` and Godot’s fixed-step movie writer at 60 fps. The recording project used a 1920 × 1080 window override. Movie capture speed depends on the video encoder and differs from the live frame rate.

## Materials and audio

`work/qa/art-prompts.txt` records the prompts for three generated textures. `assets/riot.png` is the reference used for the snowmobile’s side graphics. The other geometry and materials are defined in the game scripts and shaders. Arctic Cat and Riot belong to their respective owners. This independent game is unaffiliated with the manufacturer.

The audio regeneration scripts in `work/voice` are optional. To regenerate the original score and effects, run `effects.py` and `motor.py` from the top-level directory using Python with NumPy, SciPy and FFmpeg. Dialogue generation used the Piper voice model en_US-libritts_r-medium with its matching JSON metadata in `work/voice`, and the Python API imported in `record.py`. Run that one script with `work/voice` as the current directory. Voice model weights are separate. Details and attribution are in the game’s licenses folder.

See the [credits and third-party notices](work/Snowball/licenses/ACKNOWLEDGMENTS.txt) and [font licenses](work/Snowball/assets/type/).
