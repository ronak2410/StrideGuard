from pathlib import Path
from collections import Counter
import json, math
root=Path(__file__).resolve().parent.parent
results=[]
for p in sorted((root/'cad'/'stl').glob('*.stl')):
    verts=[]
    for line in p.read_text(encoding='ascii').splitlines():
        s=line.split()
        if s and s[0]=='vertex':
            verts.append(tuple(round(float(v),6) for v in s[1:]))
    assert verts and len(verts)%3==0, p.name
    edges=Counter()
    volume=0
    for i in range(0,len(verts),3):
        a,b,c=verts[i:i+3]
        assert len({a,b,c})==3, (p.name,'degenerate')
        for u,v in [(a,b),(b,c),(c,a)]:
            edges[tuple(sorted((u,v)))]+=1
        volume += (a[0]*(b[1]*c[2]-b[2]*c[1])+a[1]*(b[2]*c[0]-b[0]*c[2])+a[2]*(b[0]*c[1]-b[1]*c[0]))/6
    bad=sum(n!=2 for n in edges.values())
    assert bad==0, (p.name, 'nonmanifold edges',bad)
    assert abs(volume)>0, p.name
    bounds=[[min(v[i] for v in verts),max(v[i] for v in verts)] for i in range(3)]
    results.append({'file':p.name,'triangles':len(verts)//3,'nonmanifold_edges':bad,'volume_mm3':round(abs(volume),2),'bounds_mm':bounds})
assert len(results)==7
(root/'tests'/'mesh_results.json').write_text(json.dumps(results,indent=2),encoding='utf-8')
print('PASS: 7 STL meshes, closed edges and nonzero volume')

