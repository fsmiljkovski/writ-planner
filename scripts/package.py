"""Build the install archive from a strict allowlist and verify every byte."""
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED
import re
import sys

root = Path(__file__).resolve().parents[1]
addon = root / 'WritPlanner'
toc = addon / 'WritPlanner.toc'
text = toc.read_text(encoding='utf8')
version = re.search(r'^## Version: (\d+\.\d+\.\d+)$', text, re.M).group(1)
if sys.argv[1:] and sys.argv[1] != 'v' + version:
    raise SystemExit('Tag must match TOC version')
assert '## Interface: 16001\n' in text
files = [toc] + [addon / line.replace('\\', '/') for line in text.splitlines() if line.endswith('.lua')]
assert len(files) == len(set(files)) and set(files[1:]) == set(addon.rglob('*.lua'))
assert all(f.is_file() and f.resolve().is_relative_to(addon) and not f.is_symlink() for f in files)
entries = {f.relative_to(root).as_posix(): f.read_bytes().replace(b'\r\n', b'\n') for f in files}
# Required distribution notices only. No tests, repo docs or external programs.
entries['WritPlanner/LICENSE'] = (root/'LICENSE').read_bytes().replace(b'\r\n', b'\n')
entries['WritPlanner/NOTICE.txt'] = (root/'NOTICE.txt').read_bytes().replace(b'\r\n', b'\n')
output = root/'dist'/('WritPlanner-v' + version + '.zip')
output.parent.mkdir(exist_ok=True)
with ZipFile(output, 'w') as z:
    for name, data in sorted(entries.items()):
        info = ZipInfo(name, (2026, 12, 16, 0, 0, 0))
        info.create_system = 3
        info.external_attr = 0o100644 << 16
        z.writestr(info, data, compress_type=ZIP_DEFLATED, compresslevel=9)
with ZipFile(output) as z:
    assert z.testzip() is None
    assert sorted(entries) == z.namelist()
    for name, data in entries.items():
        assert z.read(name) == data and name.startswith('WritPlanner/')
print(output.name, len(entries), 'verified files')
