#!/usr/bin/env python3
# What happens to the long game when money comes from fights instead of meals? A quick look on paper, without Studio.
#   python3 tools/economy/money.py
# A short copy of design/Core-Loop/Simulate.luau with the numbers of FeedingConfig, Research, Threat and Progression on
# 24 December 2026. Genetics are one average, so compare the rows with each other and not with the real game.
# The final numbers have to come from Simulate.luau itself.
import math,random
GR=lambda st,xp:(lambda f:f[2]+(f[3]-f[2])*max(0,min(1,(xp-f[0])/(f[1]-f[0]))))({2:(0,480,.8,1.65),3:(480,1700,.72,1.22),4:(1700,3200,.81,1.13)}[st])
ST=lambda x:4 if x>=1700 else 3 if x>=480 else 2
LV=lambda t:int((math.sqrt(54*54+24*t)-54)/12)
def score(xp,t,hp=1,at=1):
    s=ST(xp)
    if s<3:return 0
    i=s-3;n=LV(t);f=n/(n+25);g=GR(s,xp)
    H=round((210,325)[i]*hp*(.8+f));D=(1,1.65)[i]*g*at*(.76+f);P=(1,1.85)[i]*g*at*(.74+1.12*f)
    return round(H/(1-.24*f)+80*D+65*P)
TRACKS=dict(Growth=(.08,None,dict(C=(180,2.5),Cell=(2,3.8))),Might=(.06,None,dict(C=(140,2.5),Scrap=(5,3.5))),Armor=(.06,None,dict(C=(140,2.5),Scrap=(5,3.5))),
 Salvage=(.08,None,dict(C=(220,2.5),Core=(1,3.4))),Luck=(.04,None,dict(C=(220,2.5),Module=(2,3.8))),Drone=(0,6,dict(C=(300,3.4),Module=(1,3.4))),Night=(10,8,dict(C=(200,3),Cell=(3,3))))
DT=[14,10,7.5,5.5,4,3]
def rnd(n):
    s=1 if n<20 else 5 if n<200 else 10 if n<2000 else 10**(math.floor(math.log10(n))-1)
    return math.floor(n/s+.5)*s
cost=lambda T,k,l:None if T[k][1] and l>=T[k][1] else {c:max(1,rnd(a*(1+l/4)**p)) for c,(a,p) in T[k][2].items()}
app=lambda g:1 if g<=1 else 1.5+.5*g if g<=21 else 12*(g/21)**.28
GV,GT=(320,29),(560,31)
def guide(z,n):
    a,b=GV if z=='V' else GT; w=1 if n<2 else (1,1,1,1.1,1.2)[(n-2)%5]
    return round((a+b*(n-1)**1.3)*w/10)*10
FULL=dict(V=dict(Scrap=10,Cell=7,Module=0,Core=1),T=dict(Scrap=30,Cell=11,Module=8,Core=1))
PL=dict(casual=(9,4.2,.5,.9),typical=(13,3.8,.7,1.1),keen=(19,3.4,.9,1.25))
def run(who,mode,seed=7,hours=600,pay=(400,1250),thr=.0,drill=0,ndrill=0,every=6,rank=None):
    # rank=(points, power): strength is never for sale. Every attack makes the training mech heavier. Might and Armor leave the shop, and every attack
    # gives battle points that raise both by themselves. Alloy (Scrap) then pays for Salvage Crew.
    T=TRACKS if not rank else {k:v for k,v in TRACKS.items() if k not in ('Might','Armor')}
    if rank:T=dict(T,Salvage=(.08,None,dict(C=(220,2.5),Scrap=(5,3.5))),Luck=(.04,None,dict(C=(220,2.5),Module=(2,3.8),Core=(1,2.6))))
    battle=0
    R=random.Random(seed);M,RAID,FIND,SK=PL[who]
    h=dict(C=1500,Scrap=12,Cell=8,Module=3,Core=0);e=dict(h);lv={k:0 for k in TRACKS};clock=26*19/M
    th=dict(V=1,T=1);gen=1;plan=0;out={};laps=0;snap={}
    def shop():
        while 1:
            b=None
            for k in T:
                c=cost(T,k,lv[k])
                if c and all(h[x]>=n for x,n in c.items()) and (b is None or c['C']<b[1]['C']): b=(k,c)
            if not b:return
            for x,n in b[1].items():h[x]-=n
            lv[b[0]]+=1
    while clock<hours*60:
        gen+=1;laps+=1;meal=((36,13),(42,14),(48,16),(48,16))[plan%4];plan+=1
        copies=min(10,laps//12);xp=0;need=3200*app(gen)*1.06;since=0;clock+=ndrill*drill
        while xp<need and clock<hours*60:
            if since>=every:
                since=0;g=xp/need*3200
                b=1.1*(1+.04*copies);p=score(3200,3200,b*(1+.06*lv['Armor']),b*(1+.06*lv['Might']))*SK
                z='T' if p>=715 else 'V';to=1
                while to<th[z] and p>=guide(z,to+1):to+=1
                win=p>=guide(z,to)*R.uniform(.9,1.1);clock+=RAID*(1 if win else .7)
                tw=(None if to<2 else ('Scrap','Cell','Core','Scrap','Cell')[(to-2)%5])
                for k,n in FULL[z].items():
                    q=int(n*FIND*(1 if win else .5)*R.uniform(.8,1.2)+.5)
                    if k=='Core':q=1 if win else 0
                    q=int(q*((1+.2*(to-1)+(.5 if tw==k else 0))*(1+.08*lv['Salvage']) if win else 1)+.5);h[k]+=q;e[k]+=q
                if mode=='fight':
                    q=int(pay[z=='T']*FIND/.7*(1 if win else .5)*(1+thr*(to-1)));h['C']+=q;e['C']+=q
                if win and to==th[z]:th[z]+=1
                if rank:
                    battle+=pay[z=='T']*(1 if win else .5)*(1+.05*(to-1))
                    while battle>=(c:=rank[0]*(1+lv['Might']/4)**rank[1]):battle-=c;lv['Might']+=1;lv['Armor']+=1
                shop()
            else:
                clock+=1;since+=1;m=M+(60/DT[lv['Drone']-1]*.25 if lv['Drone'] else 0)
                xp+=m*meal[0]*(1+.08*lv['Growth'])*(1+.03*min(28,3+laps*.2))
                if mode=='food':h['C']+=int(m*meal[1]);e['C']+=int(m*meal[1])
                shop()
        for H in (10,100,600):
            if clock>=H*60 and H not in snap:snap[H]=(laps,sum(lv.values()),th['T'],lv['Might'])
    snap[600]=(laps,sum(lv.values()),th['T'],lv['Might'])
    return snap,{k:round(100*h[k]/e[k]) for k in h}
def job(who,seed,a):return run(who,seed=seed,**a)
if __name__=="__main__":
    plan=dict(mode='fight',thr=.05,drill=.6,ndrill=5)
    rows={"now: money from meals":dict(mode='food'),"fights, same pay at every threat":dict(plan,thr=0),"PLAN: fights, +5% per threat":plan,
        "fights, +20% per threat like loot":dict(plan,thr=.2),"PLAN, attacks twice as often":dict(plan,every=3),
        "SPLIT: 8 rounds of training":dict(plan,rank=(400,2.8),ndrill=8),"SPLIT, attacks twice as often":dict(plan,rank=(400,2.8),ndrill=8,every=3)}
    from multiprocessing import Pool
    pool=Pool(4)
    for who in PL:
        print("\n"+who+"   Kaiju raised / research levels / town threat at 10, 100 and 600 h, and what is left over")
        for name,a in rows.items():
            runs=pool.starmap(job,[(who,n,a) for n in range(1,6)])
            mid=lambda f:sorted(f(r) for r in runs)[2]
            print("  %-36s"%name,"  ".join("%4d /%4d /%3d"%tuple(mid(lambda r:r[0][H][i]) for i in range(3)) for H in (10,100,600)),"  ",
                " ".join("%s %d%%"%(k,mid(lambda r:r[1][k])) for k in ("C","Scrap","Cell","Module","Core")))
    pool.close()
    print("\nstrength of a plain Voltide: growth XP, training points -> level, power")
    for x,t in ((480,0),(480,216),(480,480),(1700,1700),(1700,2160),(3200,0),(3200,1700),(3200,3200)):print("  %5d %5d   %2d  %d"%(x,t,LV(t)+1,score(x,t)))
