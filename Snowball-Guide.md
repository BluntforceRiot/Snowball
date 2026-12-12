# Snowball 1.1

Santa has one ball, ten loud snowmen and a frozen lane on Lake Superior. Wait for the gold marker to sweep across the meter. Press **Space** or tap **Roll** as it crosses your target. The release locks immediately. The swing and the roll follow.

## Start playing

- **Browser or iPad** — [Open Snowball](https://bluntforceriot.github.io/Snowball/) and tap Play to start the sound. Use landscape orientation.
- **Debian x86-64** — Open `snowball-bowling_1.1.0-1_amd64.deb` with the package installer and launch Snowball from Games.
- **Portable Linux x86-64** — Make `Snowball.x86_64` executable in Properties, then run it.
- **Windows x64** — Download the [game and launcher ZIP](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/Snowball-Windows.zip). Choose **Extract All**, keep both programs together, then open `Snowball Launcher.exe`. Choose **Full screen** if desired. If the game won’t start, select **Compatibility mode** to use OpenGL. You can also run the [standalone game](https://github.com/BluntforceRiot/Snowball/releases/download/v1.1.0/Snowball.exe) directly. Both Windows programs are unsigned.

[Find all downloads and checksums on GitHub](https://github.com/BluntforceRiot/Snowball/releases/latest).

Your first game after launch opens with a ride into the lodge. Press Space or tap **Skip** to go straight to the lane. During play, pause before switching windows. Scores and settings stay on that device or browser.

## Controls

| Action | Keyboard | Touch or mouse |
| --- | --- | --- |
| Lock the marker and roll | Space or Enter | Tap Roll or the lane |
| Change hands | H | Tap the hand label |
| Left hook, straight, right hook | Q, W, E | Select the shot at the bottom right |
| Inspect the snowmen | C | Tap the pin map |
| Pause or go back | Esc | Tap the pause icon or Back |
| Mute or restore sound | M | Tap the speaker |
| Fullscreen on desktop | F11 or Alt + Enter | Tap the corners icon on the title screen |
| Show the frame rate | F3 | Settings → Graphics → FPS counter |

**Standard** shows a dotted path. Wait for the marker to cross the center for a straight strike. A hook bends late, so start on the other side of your target. The release locks the instant you press or tap. The game adds no random error in Standard.

**On each fresh rack**, the meter moves at a slightly different speed. Watch it travel before you roll. A weak clip can leave a snowman standing. On the spare attempt, the speed stays the same and the guide reaches the nearest remaining row. Tap the pin map or press **C** for a closer look.

**Hard** uses the same swinging meter. The path is hidden. A bell-shaped random offset usually makes a small adjustment, occasionally causing a wild release or an early hook into the gutter.

Strikes count the next two rolls as a bonus. Spares count the next roll. The scorecard waits for those rolls before posting a frame total. A tenth-frame strike or spare earns the usual extra balls.

**Family voices** filters the rougher jokes in both speech and captions. It starts on for the web game and off on desktop. Music, voices, captions and the master mute switch can be changed separately. The rolling ball can flatten a passing hare, which bounces back as a blue jay carries it off.

## Graphics and performance

Open **Settings → Graphics**. Smooth is the default. The frame limit is a ceiling. The FPS counter shows what your device actually delivers.

| Preset | What it does |
| --- | --- |
| Smooth | Retains shadows and surface detail. The 3D picture is capped at 1440 × 810 on a 16:9 display. |
| Fast | Reduces 3D resolution and some lighting effects. Try this first if motion stutters or the device heats up. |
| Native | Uses the full window resolution. Use F11 on a 4K desktop to render at 3840 × 2160. This mode costs more GPU time. |

The interface stays at display resolution. The 3D models, animation, lights and snow render in game. The painted backdrop and title card have fixed texture resolutions. The mobile web release reduces model complexity and lighting costs. It needs a browser with WebGL 2, WebAssembly and gzip decompression streams. Actual performance depends on the tablet.

## Put Snowball on an iPad

1. Open [Snowball](https://bluntforceriot.github.io/Snowball/) in Safari. Tap **Share → Add to Home Screen**. Look under **View More** if needed.
2. Enable **Open as Web App** if offered, then tap **Add**. See [Apple’s iPad guide](https://support.apple.com/en-gb/guide/ipad/ipad8f1f7a29/27/ipados/27).
3. Open the new icon online. Let the game finish loading and tap **Play**. The game caches its files for later offline play. If the browser clears them, open it online again.
4. Start with **Settings → Graphics → Smooth** and a **60 FPS** limit. Try **Fast** if the tablet gets warm or stutters.

For self-hosting, unpack `Snowball-iPad-GitHub-Pages.zip` on an HTTPS server, preserving all files in the same directory. The browser needs to load the page from a web server. [GitHub Pages setup](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site) covers publishing a branch or folder.

## Updating from 1.0

On desktop, replace the portable file or install the new Debian package. Quit and reopen Snowball. In a browser or on iPad, open the game while online and let it finish loading. Reopen it once so the new offline copy takes over. Check **Settings → Credits** for version **1.1.0**. Existing scores and settings use the same save location.

## Balance checks

For straight shots, 19 of the 101 positions sampled around the center of the meter produced a strike, down from 77 in version 1.0. The test used equal steps across the central fifth of the meter. The marker is still fully under the player’s control through timing. Left and right hands produced mirrored results for all three shot types.

The test program also estimates how often a player aiming straight down the middle might score 300. With independent, normally distributed timing errors and a standard deviation of 50 milliseconds, it estimates about 45% strikes and one perfect game in 16,000. With 35 milliseconds of error it estimates one in 550. These are model estimates. The game never adjusts the odds during a streak.

## Performance measurements from version 1.0

Snowball starts in **Smooth** with a 120 FPS ceiling. A lower refresh rate, a slower device or battery saving can further limit the frame rate. For an iPad, start in Smooth with a 60 FPS limit. Switch to Fast if sustained play gets warm or stutters.

Two runs in hardware-accelerated Chromium on the same Radeon 880M laptop used an 1180 × 820 touch viewport. Each frame-rate sample spans about 4.3 seconds.

| Web scene | Before the snow and lighting changes | Optimized |
| --- | ---: | ---: |
| Smooth while aiming | 69.0 FPS | 117.5 FPS |
| Fast while aiming | 76.5 FPS | 119.9 FPS |
| Fast during a roll | 71.8 FPS | 118.9 FPS |

Fast reduced the average number of drawing commands during the roll from 1,647 to 802. The 95th-percentile frame time dropped from 23.4 ms to 9.4 ms. These are short laptop measurements. The Linux WebKit touch test also confirmed offline reloads after a complete first visit. Performance, audio and installation on a physical iPad remain unverified.

On Linux, with VSync disabled for measurement, the 1920 × 1080 test started at 48 FPS while aiming with the earlier full-resolution settings. The final Smooth test rendered the 3D scene at 1440 × 810 and averaged 141 FPS while aiming before applying the normal 120 FPS limit. The optimized build draws small snowflakes in batches, combines static parts of the models and preloads sound effects and speech. The 60 FPS video is a fixed-step recording of gameplay with timed inputs, captured in Native mode. It is independent of the live laptop measurements.

## Build checks for 1.1

- The scoring tests returned 300 for a perfect game, 150 for a game of five-pin spares, and 167 for a mixed game. Ten-frame simulations also completed in both modes.
- In 100,000 simulated Hard right hooks, 651 had wild releases and 609 gripped early. Standard applies no random release error.
- The Linux package was unpacked, checked against its file hashes and compared with the portable executable. The Windows game and launcher were exercised under Wine in OpenGL mode. Physical Windows hardware has not been tested.
- The web release uses single-threaded WebAssembly with WebGL 2. See [Godot’s web export notes](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html) for platform limitations.

## Credits

The source archive includes the Godot and font notices, the original dialogue, project art notes and voice attribution. The game uses locally synthesized Piper voices and an original music loop. A 2024 Arctic Cat Riot 9000 ATAC ES reference is mapped onto the custom sled model. The result is a stylized interpretation.
