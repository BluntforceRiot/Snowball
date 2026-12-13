"""Package a stand-alone Godot executable for Debian, with a per-user shortcut if requested."""
from pathlib import Path
import subprocess as sp
import shutil, sys, hashlib, gzip, tempfile, os
from email.utils import parsedate_to_datetime
base=Path('work')
src=base/'Snowball'
packaging=base/'qa/debian'
changelog=(packaging/'changelog').read_text()
version=changelog.split('(',1)[1].split(')',1)[0]
epoch=int(parsedate_to_datetime(changelog.split('>  ',1)[1].splitlines()[0]).timestamp())
# The input to dpkg-deb must contain only the files for this build.
scratch=tempfile.TemporaryDirectory(prefix='snowball-',dir=base)
stage=Path(scratch.name)
binary=Path('outputs/Snowball.x86_64')
app='local.snowball'
meta=stage/'DEBIAN'
data=stage/'usr'
doc=data/'share/doc/snowball-bowling'
icons=data/'share/icons/hicolor/scalable/apps'
man=data/'share/man/man6'
menu=data/'share/applications'
exe=data/'games/snowball'
for item in [doc,icons,menu,man,exe.parent,meta]:
    item.mkdir(parents=True,exist_ok=True)
def copy(src,dest,mode=0o644):
    shutil.copyfile(src,dest)
    dest.chmod(mode)
def desktop(run,icon):
    return f"""[Desktop Entry]
Type=Application
Name=Snowball
GenericName=Winter Bowling
Comment=Bowl ten frames on the shore of Lake Superior
Exec="{run}"
Icon={icon}
Terminal=false
Categories=Game;SportsGame;
Keywords=Snowball;Bowling;Christmas;Keweenaw;Santa;
StartupNotify=false
"""
copy(binary,exe,0o755)
copy(src/'assets/icon.svg',icons/(app+'.svg'))
entry=menu/(app+'.desktop')
entry.write_text(desktop('/usr/games/snowball',app))
sp.run(['desktop-file-validate',entry],check=True)
for f in list((src/'licenses').glob('*.txt'))+list((src/'assets/type').glob('*.txt')):
    (doc/f.name).write_bytes(f.read_bytes().replace(b"\r\n",b"\n"))
(doc/'copyright').write_text((src/'licenses/ACKNOWLEDGMENTS.txt').read_text()+'\n'+(src/'licenses/LICENSE.txt').read_text())
(doc/'changelog.Debian.gz').write_bytes(gzip.compress(changelog.encode(),mtime=0))
(man/'snowball.6.gz').write_bytes(gzip.compress((packaging/'snowball.6').read_bytes(),mtime=0))
files=sorted(f for f in data.rglob('*') if f.is_file())
(meta/'md5sums').write_text(''.join(hashlib.md5(f.read_bytes()).hexdigest()+'  '+str(f.relative_to(stage))+'\n' for f in files))
size=sum((f.stat().st_size+1023)//1024 for f in files)
(meta/'control').write_text(f"""Package: snowball-bowling
Version: {version}
Section: games
Priority: optional
Architecture: amd64
Installed-Size: {size}
Maintainer: BluntforceRiot <129480605+BluntforceRiot@users.noreply.github.com>
Homepage: https://bluntforceriot.github.io/Snowball/downloads/
Depends: libc6 (>= 2.31), libstdc++6, libgl1, libvulkan1, libx11-6, libxcursor1, libxi6, libxinerama1, libxrandr2, libasound2t64 | libasound2, libpulse0
Recommends: mesa-vulkan-drivers | vulkan-icd
Description: Snowball holiday bowling in the Keweenaw
 Bowl as Santa, Mrs. Claus or Rudolph under the northern lights.
 Includes Normal and Hard modes, original dialogue, music,
 animated wildlife, and keyboard, mouse and touch controls.
""")
for path in [stage, *stage.rglob('*')]:
    path.chmod(0o755 if path.is_dir() or path==exe else 0o644)
output=Path('outputs')/f'snowball-bowling_{version}_amd64.deb'
sp.run(['dpkg-deb','--root-owner-group','-Zxz','-z5','--threads-max=3','--build',stage,output],
       check=True,env={**os.environ,'SOURCE_DATE_EPOCH':str(epoch)})
output.chmod(0o644)
if '--menu' in sys.argv:
    share=Path.home()/'.local/share'
    local=share/'snowball-bowling'
    local.mkdir(parents=True,exist_ok=True)
    exe=local/'Snowball.x86_64'
    icon=local/'snowball.svg'
    copy(binary,exe,0o755)
    copy(src/'assets/icon.svg',icon)
    for f in doc.iterdir(): copy(f,local/f.name)
    installed=share/'applications'/(app+'.desktop')
    installed.parent.mkdir(exist_ok=True,parents=True)
    installed.write_text(desktop(exe,icon))
    installed.chmod(0o644)
    sp.run(['desktop-file-validate',installed],check=True)
    print("Installed per-user menu",installed,flush=True)

scratch.cleanup()
