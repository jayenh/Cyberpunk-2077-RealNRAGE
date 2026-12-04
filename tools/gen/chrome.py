import os
import re,collections
recs=sorted(set(re.findall(r'Character\.([a-z0-9_]+)',open(os.environ.get('RN_RECORDS','records.txt')).read())))
F={"Maelstrom":"maelstrom","Valentinos":"valentinos","SixthStreet":"sixthstreet","Animals":"animals","VoodooBoys":"voodooboys","Scavengers":"scavenger","TheMox":"the_mox","Wraiths":"wraiths","Barghest":"kurtz","Arasaka":"arasaka","Militech":"militech","NCPD":"ncpd"}
def tier(n):
    if n.endswith("_elite"): return 4
    if n.endswith("_rare"): return 3
    m=re.search(r'_([a-z]+)(\d)(coat)?_',n)
    return int(m.group(2)) if m else 1
def body(n):
    return "f" if re.search(r'_(wa|wba)(_rare|_elite)?$',n) else "m"
out={}
for f,k in F.items():
    cand=[r for r in recs if re.match(r'^(?:[a-z]{3}_)?%s_[a-z]'%k,r) and not re.match(r'^(mws|ina|bls|gang|sa_)',r)
          and re.search(r'_(ma|wa|mb|mba|wba)(_rare|_elite)?$',r) and not re.search(r'android|drone|chat|base_|_\d\d_|2020|hazmat|spokesperson',r)]
    seen={}
    for r in cand:
        core=re.sub(r'^[a-z]{3}_(?=%s)'%k,'',r)
        seen.setdefault(core,r)
    t=collections.defaultdict(list)
    for core,r in sorted(seen.items()):
        t[(min(tier(r),4),body(r))].append(r)
    out[f]=t
    print(f,{f"{a}{b}":len(v) for (a,b),v in sorted(t.items())})
import json; json.dump({f:{f"{a}{b}":v[:6] for (a,b),v in t.items()} for f,t in out.items()},open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'chrome.json'),'w'),indent=1)
