"""Create a separate cache profile. Never edits the normal Zomboid profile."""
from pathlib import Path
import shutil
ROOT=Path(__file__).resolve().parents[1]
profile=ROOT/'TestProfile'; dest=profile/'mods/TrailLedger'
if dest.exists():
    raise SystemExit('Test mod copy already exists. Review it before refreshing; nothing was overwritten.')
dest.parent.mkdir(parents=True,exist_ok=True); shutil.copytree(ROOT/'mod/TrailLedger',dest)
(profile/'mods/default.txt').write_text('VERSION = 1,\nmods\n{\n    mod = TheRevdaTrailLedger,\n}\nmaps\n{\n}\n')
(profile/'options.ini').write_text('version=8\nwidth=1280\nheight=800\nfullScreen=false\nborderless=false\nlanguage=EN\n')
print('Created isolated cache:',profile)
