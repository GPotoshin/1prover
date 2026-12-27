# exprs.py BIN SEED COUNT: random expressions with their values. What real Odin calculates has to be proved, and one more than that must not be.
import random,subprocess,sys,os,re,tempfile
BIN,SEED,COUNT=sys.argv[1],int(sys.argv[2]),int(sys.argv[3])
ODIN='/usr/local/Paquets/odin-macos-arm64-nightly+2026-12-01/odin'
R=random.Random(SEED)
BITS={'u8':8,'i8':8,'u16':16,'i16':16,'u32':32,'i32':32,'u64':64,'i64':64,'int':64,'uint':64}
def limits(t):
    n=BITS[t]
    return (0,2**n-1) if t[0]=='u' else (-2**(n-1),2**(n-1)-1)
def value(t):
    lo,hi=limits(t)
    return R.choice([lo,hi,hi-1,lo+1,0,1,2,3,7,R.randint(lo,hi),R.randint(max(lo,-100),min(hi,100))])
def lit(t,small=False):
    n=R.choice([0,1,2,3,5,7,8] if small else [0,1,2,3,7,10,100,127])
    return f'(-{n})' if t[0]!='u' and R.random()<0.25 else str(n)
def expr(t,vars,depth):
    # an expression of type t that has at least one variable in it
    if depth==0: return R.choice(vars[t])
    k=R.random()
    sub=lambda: expr(t,vars,depth-1)
    def pair():
        x,y=sub(),sub()
        c=R.random()
        if c<0.35: x=lit(t)
        elif c<0.55: y=lit(t)
        return x,y
    if k<0.36:
        x,y=pair(); return f'({x} {R.choice(["+","-","*"])} {y})'
    if k<0.50:
        x,y=pair(); op=R.choice(["/","%","%%"])
        return f'({x} {op} D_{t}({y}))' # never zero
    if k<0.62:
        x,y=pair(); return f'({x} {R.choice(["&","|","~","&~"])} {y})'
    if k<0.70:
        x=sub(); n=R.randint(0,BITS[t]+1); return f'({x} {R.choice(["<<",">>"])} {n})'
    if k<0.84:
        x,y=pair(); return f'{R.choice(["min","max"])}({x}, {y})'
    if k<0.88:
        x=sub(); return f'clamp({x}, 1, 100)'
    if k<0.92: return f'abs({sub()})'
    if k<0.97:
        x,y=pair(); return f'({x} if {R.choice(vars[t])} {R.choice(["<","<=","==",">"])} {lit(t)} else {y})'
    u=R.choice(list(BITS)); return f'{t}({expr(u,vars,depth-1)})'
tests=[]
for i in range(COUNT):
    vars={}; params=[]; given=[]
    for t in BITS: vars[t]=[f'{t}_a',f'{t}_b']
    t=R.choice(list(BITS)); e=expr(t,vars,R.randint(1,3))
    used=[v for t2 in BITS for v in vars[t2] if re.search(rf'\b{v}\b',e)]
    vals={v:value(v[:-2]) for v in used}
    tests.append((t,e,used,vals))
d=tempfile.mkdtemp(prefix='exprs_')
def code(e): return re.sub(r'D_(\w+)\(',lambda m:f'd_{m[1]}(',e)
helpers=''.join(f'd_{t} :: proc(x: {t}) -> {t} {{ return 1 if x == 0 {"|| x == -1" if t[0]!="u" else ""} else x }}\n' for t in BITS)
src='package exprs\nimport "core:fmt"\n'+helpers
src+=''.join(f'e{i} :: proc({", ".join(f"{v}: {v[:-2]}" for v in used)}) -> int {{ x := {code(e)}; return int(x) }}\n' for i,(t,e,used,vals) in enumerate(tests))
src+='main :: proc() {\n'+''.join(f'\tfmt.println({i}, e{i}({", ".join(str(vals[v]) for v in used)}))\n' for i,(t,e,used,vals) in enumerate(tests))+'}\n'
os.mkdir(d+'/run'); open(d+'/run/run.odin','w').write(src)
o=subprocess.run([ODIN,'run',d+'/run',f'-out:{d}/run/run.bin'],capture_output=True,text=True)
if o.returncode: print(o.stderr[:3000]); sys.exit(1)
true={int(l.split()[0]):int(l.split()[1]) for l in o.stdout.split('\n') if l}
s='package exprs\n'
for t in BITS: s+=f'// @Verif ensures result == (1 if x == 0 {"|| x == -1" if t[0]!="u" else ""} else x)\nd_{t} :: proc(x: {t}) -> {t} {{ return 1 if x == 0 {"|| x == -1" if t[0]!="u" else ""} else x }}\n'
for i,(t,e,used,vals) in enumerate(tests):
    for wrong in (0,1):
        n=true[i]
        if wrong: n=n+1 if n<2**63-1 else n-1
        req=' && '.join(f'{v} == {vals[v]}' for v in used)
        s+=f'// @Verif requires {req}\n// @Verif ensures result == {n if n>-2**63 else "min(int)"}\ne{i}{"_wrong" if wrong else ""} :: proc({", ".join(f"{v}: {v[:-2]}" for v in used)}) -> int {{ x := {code(e)}; return int(x) }}\n'
open(d+'/exprs.odin','w').write(s)
h=tempfile.mkdtemp(prefix='home_',dir=d)
o=subprocess.run([BIN,d+'/exprs.odin','-no-cache','-all','-jobs:4','-without:examples'],capture_output=True,text=True,env={**os.environ,'HOME':h},timeout=300)
v={}
for l in o.stdout.split('\n'):
    m=re.match(r'  (\w+) +(proved|not proved|not verified|trusted)\b',l)
    if m: v[m[1]]=m[2]
bad=0
for i,(t,e,used,vals) in enumerate(tests):
    a,b=v.get(f'e{i}'),v.get(f'e{i}_wrong')
    if a!='proved' or b!='not proved':
        bad+=1; print(('FALSE PROOF ' if b=='proved' else '')+f'e{i}: right {a}, wrong {b}: {code(e)} with {vals} is {true[i]}')
print(f'{COUNT} expressions, {bad} of them not as they should be, {d}', [l for l in o.stdout.split(chr(10)) if ' of work on' in l])
if 'panic' in o.stdout+o.stderr or 'crash' in o.stdout+o.stderr: print('PANIC',(o.stdout+o.stderr)[-600:])
