import json,math,random,pathlib
ROOT=pathlib.Path(__file__).resolve().parents[1]
def trace(l,angle):
 p=l['start'].copy();a=math.radians(angle);v={'x':math.sin(a)*2.4,'y':-math.cos(a)*2.4};hits=transits=cool=0;out=[];contacts=[];grazed=False
 for step in range(l['limit']):
  p={k:p[k]+v[k] for k in p}
  for k,lo,hi in [('x',10,310),('y',10,470)]:
   if p[k]<lo:p[k]=2*lo-p[k];v[k]=abs(v[k])
   if p[k]>hi:p[k]=2*hi-p[k];v[k]=-abs(v[k])
  for index,n in enumerate(l['pegs']):
   dx=p['x']-n['x'];dy=p['y']-n['y'];d=math.hypot(dx,dy);r=n['r']+5
   if 0.00001<d<r:
    nx=dx/d;ny=dy/d;dot=v['x']*nx+v['y']*ny;p={'x':n['x']+nx*(r+.02),'y':n['y']+ny*(r+.02)}
    if dot<0:
     v['x']-=2*dot*nx;v['y']-=2*dot*ny;hits+=1
     contacts.append(index);grazed |= -dot < 2.4*.52
  if cool>0:cool-=1
  else:
   did=False
   for g in l['gates']:
    for f,t in [(g['a'],g['b']),(g['b'],g['a'])]:
     if not did and math.hypot(p['x']-f['x'],p['y']-f['y'])<17:
      s=math.hypot(v['x'],v['y']);p={'x':t['x']+v['x']/s*24,'y':t['y']+v['y']/s*24};transits+=1;cool=20;did=True
  out.append((p.copy(),hits,transits,step,tuple(contacts),grazed,v.copy()))
 return out
levels=[]
for world in range(8):
 count=10 if world<4 else 6
 for j in range(count):
  rng=random.Random(19300+world*100+j)
  l=dict(id=len(levels)+1,world=world,start={'x':160,'y':430},goal={},pegs=[],gates=[],solution=0,hits=1 if world in [0,2,4,5,6,7] else (2 if world==1 else 3),transits=1 if world>=2 else 0,limit=1050+world*60)
  for row in range(5):
   for col in range(4):
    if rng.random()<.16:continue
    l['pegs'].append(dict(x=51+col*72+rng.uniform(-10,10),y=72+row*66+rng.uniform(-9,9),r=rng.choice([9,10,11,12])))
  if world>=2:l['gates']=[{'a':{'x':45,'y':385},'b':{'x':275,'y':115}}]
  candidates=list(range(-140,141));rng.shuffle(candidates)
  if world==0 and j==0:candidates=[-30,-25,25,30,15]+candidates
  found=False
  for half in candidates:
   angle=half*.5;path=trace(l,angle)
   for p,h,t,step,*_ in path:
    if h<l['hits'] or t<l['transits'] or step<60 or step>850:continue
    if not (35<p['x']<285 and 35<p['y']<380):continue
    if math.hypot(p['x']-160,p['y']-430)<100:continue
    if any(math.hypot(p['x']-n['x'],p['y']-n['y'])<n['r']+37 for n in l['pegs']):continue
    if any(math.hypot(p['x']-a['x'],p['y']-a['y'])<47 for g in l['gates'] for a in g.values()):continue
    capture=None
    for k,(q,qh,qt,qs,*_) in enumerate(path):
     if qh>=l['hits'] and qt>=l['transits'] and math.hypot(q['x']-p['x'],q['y']-p['y'])<17:
      prev=path[k-1][0] if k else l['start'];dx=q['x']-prev['x'];dy=q['y']-prev['y'];speed=math.hypot(dx,dy)
      capture=abs((p['x']-q['x'])*dy-(p['y']-q['y'])*dx)/speed if speed else 999
      break
    if capture is None or capture>4:continue
    l['goal']=p;l['solution']=angle;found=True;break
   if found:break
  if not found:raise RuntimeError((world,j))
  levels.append(l)

def distance(a,b):
 return math.hypot(a['x']-b['x'],a['y']-b['y'])

def original_finish(level):
 return next(row for row in trace(level,level['solution'])
             if row[1]>=level['hits'] and row[2]>=level['transits'] and distance(row[0],level['goal'])<17)

def marker_pair(path,finish,level):
 # Use a clean segment, away from pegs, walls, portals and the ring.
 for step in range(finish-18,24,-1):
  a,b=path[step-10],path[step]
  if b[1:3]!=a[1:3] or distance(a[0],b[0])<23.9:continue
  if all(24<p['x']<296 and 24<p['y']<456 and distance(p,level['goal'])>26 and
         all(distance(p,n)>n['r']+13 for n in level['pegs']) and
         all(distance(p,g)>28 for gate in level['gates'] for g in gate.values())
         for p in (a[0],b[0])):return [a[0],b[0]]
 return None

# Keep the original geometry and IDs so existing saved progress refers to the same boards.
legacy_portals=levels[20:]
ordered=sorted((l for l in legacy_portals if len(set(original_finish(l)[4]))>=2),
               key=lambda l:(-l['hits'],l['id']))
assert len(ordered)>=26,len(ordered)
order_ids={l['id'] for l in ordered[:10]}
combo_ids={l['id'] for l in ordered[10:26]}
corridor_count=0
for l in levels:
 if l['id']<=10:l['world']=0
 elif l['id']<=20:l['world']=2
 elif l['id'] in order_ids|combo_ids:
  l['world']=4 if l['id'] in order_ids else 6
  l['order']=list(dict.fromkeys(original_finish(l)[4]))[:2]
 else:
  l['world']=3
  p=trace(l,l['solution'])
  markers=marker_pair(p,original_finish(l)[3],l)
  if corridor_count<6 and markers:
   l['world']=5;l['corridor']=markers;corridor_count+=1
assert corridor_count==6

def capture(level,path):
 peg_index=marker_index=0
 order=level.get('order',[])
 markers=level.get('corridor',[])
 previous_contacts=()
 for p,hits,transits,step,contacts,grazed,v in path:
  for peg in contacts[len(previous_contacts):]:
   if peg_index<len(order) and peg==order[peg_index]:peg_index+=1
  previous_contacts=contacts
  if marker_index<len(markers) and distance(p,markers[marker_index])<8:marker_index+=1
  if (hits>=level['hits'] and transits>=level['transits'] and
      (not level.get('grazing') or grazed) and peg_index==len(order) and marker_index==len(markers) and
      distance(p,level['goal'])<17):
   ring=level['goal']
   return abs((ring['x']-p['x'])*v['y']-(ring['y']-p['y'])*v['x'])/2.4
 return math.inf

def new_level(world,index):
 rng=random.Random(74100+world*100+index)
 for _ in range(2500):
  angle=rng.randint(-112,112)/2
  start={'x':rng.randint(104,216),'y':rng.randint(412,445)}
  l=dict(world=world,start=start,goal={},pegs=[],gates=[],solution=angle,
         hits=2 if world in [2,4,6] else 1,transits=int(world in [3,6]),limit=360)
  for row in range(4):
   for col in range(4):
    if rng.random() < (.59 if world in [0,1] else .26):continue
    l['pegs'].append(dict(x=49+col*72+rng.randint(-17,17),y=92+row*73+rng.randint(-16,16),r=rng.randint(10,14)))
  if l['transits']:
   l['gates']=[{'a':{'x':rng.randint(35,97),'y':rng.randint(317,395)},
                'b':{'x':rng.randint(224,286),'y':rng.randint(83,153)}}]
  if world==1:l['grazing']=True
  path=trace(l,angle)
  for row in path[55:255:3]:
   p,h,t,step,contacts,grazed,_=row
   if h<l['hits'] or t<l['transits'] or (world in [0,1,2] and h!=l['hits']):continue
   if world==1 and not grazed:continue
   if not (32<p['x']<288 and 33<p['y']<394) or distance(p,start)<90:continue
   if any(distance(p,n)<n['r']+24 for n in l['pegs']):continue
   if any(distance(p,g)<37 for gate in l['gates'] for g in gate.values()):continue
   trial=dict(l,goal=p)
   if world in (4,6):
    distinct=list(dict.fromkeys(contacts))
    if len(distinct)<2:continue
    trial['order']=distinct[:2]
   if world==5:
    markers=marker_pair(path,step,trial)
    if not markers:continue
    trial['corridor']=markers
    a,b=markers;dx=(b['x']-a['x'])/24;dy=(b['y']-a['y'])/24
    middle={k:(a[k]+b[k])/2 for k in a}
    posts=[dict(x=middle['x']-sign*dy*21,y=middle['y']+sign*dx*21,r=9) for sign in (-1,1)]
    if not all(20<n['x']<300 and 20<n['y']<460 and
               all(distance(n,m)>m['r']+20 for m in l['pegs']) and distance(n,p)>38 for n in posts):continue
    trial['pegs']=l['pegs']+posts
   if capture(trial,trace(trial,angle))<=5:
    return trial
 raise RuntimeError((world,index))

for world in range(7):
 for index in range(16-sum(l['world']==world for l in levels)):
  levels.append(dict(new_level(world,index),id=len(levels)+1))
levels.sort(key=lambda l:(l['world'],l['id']))
assert len(levels)==112
for l in levels:assert capture(l,trace(l,l['solution']))<=8,l['id']
(ROOT/'Resources/Circuits.json').write_text(json.dumps(levels,separators=(',',':'))+'\n')
print(f'{len(levels)} circuits across seven workshops')
