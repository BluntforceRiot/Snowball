"""Package the native launcher and an exported 64-bit Godot game together."""
from pathlib import Path
import sys
from zipfile import ZipFile, ZIP_DEFLATED
here = Path(__file__).resolve().parent
out = here.parents[1] / 'outputs'
game = Path(sys.argv[1]) if len(sys.argv) > 1 else here.parents[1] / 'work/export/native/Snowball.exe'
launcher = out / 'Snowball Launcher.exe'
for f in (game, launcher):
    with f.open('rb') as exe:
        if exe.read(2) != b'MZ':
            raise SystemExit(f'Expected a Windows build at {f}')
with ZipFile(out / 'Snowball-Windows.zip', 'w', ZIP_DEFLATED, compresslevel=7) as z:
    z.write(game, 'Snowball/Snowball.exe')
    z.write(launcher, 'Snowball/Snowball Launcher.exe')
    z.writestr('Snowball/Read me.txt', (here / 'Readme.txt').read_text().replace('\n','\r\n').encode())
