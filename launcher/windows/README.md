# Windows launcher

The optional launcher starts the copy of `Snowball.exe` in its own directory. Extract the entire ZIP first. Neither program needs an installer. **Full screen** starts the game in full screen. **Compatibility mode** uses Godot’s OpenGL renderer for one run. Use Tab and Space for the options, Enter to play and Esc to close.

On Linux, install Python 3 and the MinGW-w64 x86-64 compiler and binutils. From the repository root, export the Windows game as described in the main README, then run

```sh
sh launcher/windows/build.sh
python3 launcher/windows/package.py work/export/native/Snowball.exe
```

The script embeds the cover and game icon from `docs/`. The finished archive is `outputs/Snowball-Windows.zip`. The launcher uses Windows system libraries and never downloads the game. The distributed Windows binaries are unsigned.
