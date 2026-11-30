"""Package only the mod subtree, excluding test profiles and fixtures."""
from pathlib import Path
import zipfile, hashlib, json
ROOT=Path(__file__).resolve().parents[1]; OUT=ROOT/'Releases'; OUT.mkdir(exist_ok=True)
archive=OUT/'TrailLedger-0.1.0-PZ42.zip'
if archive.exists(): raise SystemExit('Archive already exists; nothing overwritten.')
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED) as z:
    for path in sorted((ROOT/'mod').rglob('*')):
        if path.is_file(): z.write(path,path.relative_to(ROOT/'mod').as_posix())
    z.write(ROOT/'README.md','TrailLedger/README.md'); z.write(ROOT/'LICENSE','TrailLedger/LICENSE')
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    assert all(name.startswith('TrailLedger/') for name in z.namelist())
    assert not any('Fixture' in name or 'TestProfile' in name for name in z.namelist())
checksum=hashlib.sha256(archive.read_bytes()).hexdigest()
(OUT/'SHA256SUMS.txt').write_text(checksum+'  '+archive.name+'\n')
print(archive.name,archive.stat().st_size,checksum)
