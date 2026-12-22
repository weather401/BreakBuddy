from pathlib import Path
import hashlib, re, sys, zipfile, shutil
sys.path.insert(0,str(Path(__file__).parent/'pe'))
import lief
out=Path('dist/BreakBuddy')
version=re.search(r'config/version="([^"]+)"',Path('project/project.godot').read_text())[1]
zip_path=out.parent/f'BreakBuddy-{version}-Windows-x64.zip'
files=[out/n for n in ('BreakBuddy.exe','BreakBuddy.pck','activity.dll')]
for path in Path('package').rglob('*'):
    if not path.is_file() or path.name.startswith('.'): continue
    dest=out/path.relative_to('package')
    dest.parent.mkdir(parents=True,exist_ok=True)
    if path.suffix in ('.cmd','.txt'):
        dest.write_bytes(path.read_text().replace('\n','\r\n').encode('utf8'))
    else: shutil.copyfile(path,dest)
    files.append(dest)
for file in [files[0],files[2]]:
    pe=lief.PE.parse(str(file))
    assert pe.header.machine==lief.PE.Header.MACHINE_TYPES.AMD64
    print(file,pe.header.machine)
    if file.suffix=='.dll':
        assert 'idle_room_activity_init' in [e.name for e in pe.get_export().entries]
        assert file.read_bytes()==Path('project/native/activity.dll').read_bytes()
        print(list(pe.libraries))
log=Path('reports/export.log').read_text()
assert all(x in log for x in ['res://native/activity.gdextension','res://.godot/extension_list.cfg','res://data/weather/cities.bin','res://scenes/desktop','res://scripts/desktop.gdc'])
assert not any(x in log for x in ['res://tests/','.dylib','SCRIPT ERROR','Failed to export'])
assert files[1].read_bytes()[:4]==b'GDPC'
with zipfile.ZipFile(zip_path,'w',zipfile.ZIP_DEFLATED,compresslevel=5) as z:
    for f in files: z.write(f,f.relative_to(out.parent))
with zipfile.ZipFile(zip_path) as z:
    assert not z.testzip()
    print(z.namelist())
print(zip_path,zip_path.stat().st_size)
digest=hashlib.sha256(zip_path.read_bytes()).hexdigest()
zip_path.with_suffix('.zip.sha256').write_text(f'{digest}  {zip_path.name}\n')
print(digest)
