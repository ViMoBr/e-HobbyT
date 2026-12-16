#!/usr/bin/env python3
"""Independent numerical checks of V0 layout (not a strength or safety validation)."""
from collections import Counter
from pathlib import Path
import math as m
import re

text = Path(__file__).with_name('parameters.scad').read_text()
def scalar(name):
    match = re.search(r'^'+re.escape(name)+r'\s*=\s*([0-9.]+)\s*;', text, re.M)
    if not match:
        raise ValueError(f'Parameter {name} must be a numeric literal for this check')
    return float(match.group(1))

R, e, rr, cl = (scalar(k) for k in ('roller_pitch_r','ecc','roller_od','profile_clear'))
rr /= 2
N = int(scalar('roller_n'))
S = int(scalar('profile_samples'))

def prof(t):
    x, y = R*m.cos(t)-e*m.cos(N*t), R*m.sin(t)-e*m.sin(N*t)
    dx,dy = -R*m.sin(t)+N*e*m.sin(N*t), R*m.cos(t)-N*e*m.cos(N*t)
    L = m.hypot(dx,dy)
    return (x-(rr+cl)*dy/L, y+(rr+cl)*dx/L)

P = [prof(2*m.pi*i/S) for i in range(S)]
segments=[]
for (x,y),(xx,yy) in zip(P,P[1:]+P[:1]):
    dx,dy=xx-x,yy-y
    segments.append((x,y,dx,dy,dx*dx+dy*dy))

def edge_distance(px,py):
    best=float('inf'); inside=False
    for x,y,dx,dy,l2 in segments:
        t=max(0,min(1,((px-x)*dx+(py-y)*dy)/l2))
        d=(px-x-t*dx)**2+(py-y-t*dy)**2
        best=min(best,d)
        if (y>py)!=(y+dy>py) and px<x+(py-y)*dx/dy:
            inside=not inside
    return -m.sqrt(best) if inside else m.sqrt(best)

# One complete input revolution, all 11 fixed rollers, transformed into disk frame.
gmin, gmax = float('inf'), -float('inf')
for i in range(73):
    a=2*m.pi*i/72
    b=a/(N-1) # inverse rotation of disk
    gaps=[]
    for j in range(N):
        t=2*m.pi*j/N
        x,y=R*m.cos(t)-e*m.cos(a),R*m.sin(t)-e*m.sin(a)
        px,py=x*m.cos(b)-y*m.sin(b),x*m.sin(b)+y*m.cos(b)
        gaps.append(edge_distance(px,py)-rr)
    gmin=min(gmin,min(gaps)); gmax=max(gmax,min(gaps))
assert gmin >= cl-0.01, (gmin,cl)
assert gmax <= cl+0.02, (gmax,cl)
print(f'Cycloid: {N-1}:1, min gap {gmin:.3f} mm, max nearest gap {gmax:.3f} mm (73 positions)')

# Verify the other half of the conventional mechanism: the slow carrier rotates
# concentrically with the disk orientation, but its pins do not orbit eccentrically.
# For each orientation, each fixed-carrier roller fits its matching orbiting hole.
ro=scalar('output_r')
oro=scalar('output_roller_od')/2
oc=scalar('output_clear')
hole=oro+e+oc
pin_gaps=[]
for i in range(73):
    a=2*m.pi*i/72
    b=-a/(N-1)
    for j in range(int(scalar('output_n'))):
        t=b+2*m.pi*j/scalar('output_n')
        px,py=ro*m.cos(t),ro*m.sin(t)
        hx,hy=px+e*m.cos(a),py+e*m.sin(a)
        pin_gaps.append(hole-oro-m.hypot(px-hx,py-hy))
assert min(pin_gaps)>=oc-1e-8
print(f'Output sleeves in orbiting holes: min radial gap {min(pin_gaps):.3f} mm (73 positions)')
assert scalar('output_plate_r')<scalar('crown_cover_inner')
assert scalar('support_inner')*m.cos(m.pi/96)>scalar('rotor_r')
print(f'Cover/flange radial gap {scalar("crown_cover_inner")-scalar("output_plate_r"):.2f} mm; ring outside rotor sweep')

# Ligaments: circular hole envelopes vs actual profile, at each pin center.
ro=scalar('output_r')
hole=scalar('output_roller_od')/2+e+scalar('output_clear')
webs=[]
for j in range(int(scalar('output_n'))):
    t=2*m.pi*j/scalar('output_n')
    d=edge_distance(ro*m.cos(t),ro*m.sin(t))
    assert d<0
    webs.append(-d-hole)
assert min(webs)>0.8, webs
web_inner=ro-hole-scalar('ecc_bearing_od')/2
assert web_inner>1.5
print(f'Output-hole webs: outside >= {min(webs):.2f} mm; inner {web_inner:.2f} mm (geometry only)')

# Rotor magnet corners + pole pitch; radial vent openings do not cut backing under magnets.
mr,ml,mw,Rm=[scalar(k) for k in ('mag_r','mag_l','mag_w','rotor_r')]
assert m.hypot(mr+ml/2,mw/2)<Rm
assert m.atan2(mw/2,mr-ml/2)<m.pi/scalar('mag_n')
print(f'Rotor: magnet outer corner {m.hypot(mr+ml/2,mw/2):.2f} mm; rim {Rm-m.hypot(mr+ml/2,mw/2):.2f} mm')

# Electromagnetic screening assumptions; V1 increases magnet separation by 1 mm.
# B and kw remain comparison hypotheses, not a prediction for the new air gap.
p=int(scalar('mag_n'))//2
r1=(mr-ml/2)*1e-3;r2=(mr+ml/2)*1e-3
B,kw,turns,series = .45,.85,20,4
lam=B*(r2*r2-r1*r1)/p*kw*turns*series
kt=1.5*p*lam*m.sqrt(2)
Rphase=.0175*series*turns*.045/.35
speed=750*(N-1)
print(f'Total magnet-face gap {(scalar("coil_t")+2*scalar("bobbin_flange_t")+2*scalar("airgap")):.2f} mm')
print(f'Assumed lambda {lam*1000:.3f} mWb-turn; Kt {kt:.4f} Nm/A rms; R20 {Rphase:.3f} ohm')
for T in (1,1.27,5):
    I=T/((N-1)*.8*kt)
    print(f'{T:.2f} Nm output: {I:.2f} Arms, copper loss {3*Rphase*I*I:.1f} W at 20 C')
print(f'Input {speed:.0f} rpm; electrical frequency {speed*p/60:.0f} Hz')

# Exported meshes: ASCII STL facets, closed edge usage and non-degenerate triangles.
# This does not prove a collision-free assembly nor material suitability.
volumes = {}
for path in sorted(Path(__file__).with_name('build').glob('*.stl')):
    vertices = []
    for line in path.read_text().splitlines():
        data = line.split()
        if data and data[0] == 'vertex':
            vertices.append(tuple(map(float, data[1:])))
    assert len(vertices)>0 and len(vertices)%3==0, path
    edges = Counter()
    v6 = 0.0
    for a,b,c in zip(vertices[::3],vertices[1::3],vertices[2::3]):
        assert len({a,b,c})==3, (path, a,b,c)
        for i,j in ((a,b),(b,c),(c,a)):
            edges[tuple(sorted((i,j)))]+=1
        v6 += (a[0]*(b[1]*c[2]-b[2]*c[1]) + a[1]*(b[2]*c[0]-b[0]*c[2]) + a[2]*(b[0]*c[1]-b[1]*c[0]))
    assert all(v==2 for v in edges.values()), path
    volumes[path.stem] = abs(v6)/6
    assert volumes[path.stem]>0, path
if volumes:
    print(f'{len(volumes)} STL: incidences fermées, pas de triangle à sommets répétés')
if 'rotor' in volumes and 'rotor_ref' in volumes:
    ref,light = (volumes[k]*.00785 for k in ('rotor_ref','rotor'))
    print(f'Steel mass (rho=7.85 g/cm3), per plate: {ref:.2f} g full, {light:.2f} g vented, delta {ref-light:.2f} g')
