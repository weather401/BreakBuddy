"""Copy the existing ICNS PNG renditions and project version to the Windows resources."""
from pathlib import Path
import re, struct, sys
sys.path.insert(0,str(Path(__file__).parent/'pe'))
import lief

app=Path('dist/BreakBuddy/BreakBuddy.exe')
version=re.search(r'config/version="([^"]+)"',Path('project/project.godot').read_text())[1]
major,minor,patch=map(int,version.split('.'))
original=Path('project/art/Pause.icns').read_bytes()
png={}
i=8
while i<len(original):
    kind,n=struct.unpack_from('>4sI',original,i)
    if n<8: raise ValueError('Invalid icon length')
    image=original[i+8:i+n]
    if image.startswith(b'\x89PNG'):
        png[struct.unpack_from('>I',image,16)[0]]=image
    i+=n
pe=lief.PE.parse(str(app))
nodes={n.id:n for n in pe.resources.childs}
sizes=[32,64,128,256]
group=struct.pack('<HHH',0,1,len(sizes))
for node in list(nodes[3].childs):
    if node.id>len(sizes):
        nodes[3].delete_child(node)
        continue
    size=sizes[node.id-1]
    node.childs[0].content=list(png[size])
    group+=struct.pack('<BBBBHHIH',size%256,size%256,0,0,1,32,len(png[size]),node.id)
nodes[14].childs[0].childs[0].content=list(group)
def wide(s): return (s+'\0').encode('utf-16-le')
def pad(b): return b+b'\0'*(-len(b)%4)
def block(key,value=b'',children=(),text=True):
    body=pad(struct.pack('<HHH',0,len(value)//(2 if text else 1),int(text))+wide(key))+value
    for child in children: body=pad(body)+child
    return struct.pack('<H',len(body))+body[2:]
v=[(major<<16)|minor,patch<<16]
fixed=struct.pack('<13I',0xfeef04bd,0x10000,*v,*v,63,0,0x40004,1,0,0,0)
fields=dict(FileVersion=version,ProductVersion=version,ProductName='BreakBuddy',
    FileDescription='摸鱼搭子 BreakBuddy',OriginalFilename=app.name)
strings=block('StringFileInfo',children=[block('040904b0',children=[block(k,wide(v)) for k,v in fields.items()])])
locale=block('VarFileInfo',children=[block('Translation',struct.pack('<HH',0x409,1200),text=False)])
nodes[16].childs[0].childs[0].content=list(block('VS_VERSION_INFO',fixed,[strings,locale],False))
builder=lief.PE.Builder(pe)
builder.build_resources(True).build()
out=app.with_suffix('.tmp')
builder.write(str(out))
result=lief.PE.parse(str(out))
assert [bytes(x.pixels) for x in result.resources_manager.icons]==[png[s] for s in sizes]
assert 'BreakBuddy' in str(result.resources_manager.version)
assert result.entrypoint==pe.entrypoint and result.get_section('.text').content==pe.get_section('.text').content
assert bytes(result.resources_manager.manifest,'utf8')==bytes(pe.resources_manager.manifest,'utf8')
print(result.resources_manager.version)
out.replace(app)
