"""Refresh this checkout's isolated test mod and opt into native-inventory tests."""
from pathlib import Path
import shutil
ROOT=Path(__file__).resolve().parents[1]; profile=ROOT/'TestProfile'
if not (profile/'options.ini').exists(): raise SystemExit('Prepare the isolated profile first.')
shutil.copytree(ROOT/'mod/TrailLedger',profile/'mods/TrailLedger',dirs_exist_ok=True)
(profile/'Lua').mkdir(exist_ok=True)
(profile/'Lua/trail-ledger-test-profile').write_text('isolated\n')
shutil.copyfile(ROOT/'scripts/native_fixture.lua',profile/'mods/TrailLedger/42/media/lua/client/TLNativeFixture.lua')
print('Native fixture is enabled only in this checkout\'s TestProfile.')
