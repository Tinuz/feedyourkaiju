# How much room a unit needs around the point it turns on, at rest and in every clip. A street of 45 leaves 22.5.
#   blender --background --factory-startup --python-exit-code 1 --python tools/army/reach.py -- Guardian1 Guardian2 Guardian3
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import armykit,moves
from armykit import *
for n in sys.argv[sys.argv.index("--")+1:]:
    u=fetch(n); lo,hi,r=u.bounds(); out=["rest %.1f"%r]
    for c in moves.clips(n):
        m=w=h=0
        for f in range(c.frames+1):
            a,b,q=u.bounds(c.at(u,f/RATE).solve()); m=max(m,q); w=max(w,b.x-a.x); h=max(h,b.y)
        out.append("%s reach %.1f wide %.1f high %.1f"%(c.name,m,w,h))
    print("REACH",n,"; ".join(out))
