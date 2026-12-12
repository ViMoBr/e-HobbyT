"""Contrôle des STL ASCII produits par OpenSCAD, avec les cotes par défaut."""
from collections import Counter
from pathlib import Path
from math import isclose

for name, dims, holes in [('mors', (40,32,5), 4), ('lame', (100,32,1.6), 8)]:
    path = Path('build') / (name + '.stl')
    vertices = [tuple(map(float, s.split()[1:])) for s in path.read_text().splitlines()
                if s.strip().startswith('vertex ')]
    assert vertices and len(vertices) % 3 == 0, path
    edges = Counter()
    for i in range(0,len(vertices),3):
        a,b,c = vertices[i:i+3]
        edges.update([(a,b),(b,c),(c,a)])
    assert all(a != b and n == edges[b,a] == 1 for (a,b),n in edges.items()), path
    chi = len(set(vertices)) - len(edges)//2 + len(vertices)//3
    assert chi == 2-2*holes, (path,chi)
    spans = [max(axis)-min(axis) for axis in zip(*vertices)]
    assert all(isclose(v,w,abs_tol=0.001) for v,w in zip(spans,dims)), spans
    print(path, spans, 'mm, arêtes et caractéristique d’Euler conformes')
