#!/bin/sh
# Build the portable launcher with MinGW-w64. The game remains a separate file.
set -eu
cd "$(dirname "$0")/../.."
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
mkdir -p outputs
cp docs/downloads/images/snowball.png "$temp/cover.png"
# Put the existing PNG icon into a single-entry ICO container.
python3 - "$temp/game.ico" <<'PY'
import struct, sys
from pathlib import Path
icon = Path('docs/index.icon.png').read_bytes()
assert icon[:8] == b'\x89PNG\r\n\x1a\n' and struct.unpack_from('>II', icon, 16) == (256, 256)
Path(sys.argv[1]).write_bytes(struct.pack('<HHHBBBBHHII', 0,1,1,0,0,0,0,1,32,len(icon),22) + icon)
PY
x86_64-w64-mingw32-windres -I "$temp" launcher/windows/launcher.rc -O coff -o "$temp/resources.o"
x86_64-w64-mingw32-gcc -std=c11 -Wall -Wextra -Werror -Os -s -municode -mwindows \
    -static-libgcc -Wl,--no-insert-timestamp launcher/windows/launcher.c "$temp/resources.o" \
    -lole32 -lgdi32 -lwindowscodecs -lshlwapi -luuid -o 'outputs/Snowball Launcher.exe'
