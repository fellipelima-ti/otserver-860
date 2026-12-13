#!/usr/bin/env python3
"""FolgaOt - acha (e com "aplicar" corrige) ids de item do cliente que ficaram sem conversao nos scripts de data/scripts/quests_canary,
comparando cada linha com o script original do Canary. Uso: python3 tools/varrer_ids_canary.py <canary>/data-otservbr-global/scripts/quests [aplicar]"""
import re,sys,glob,difflib,os,json
sys.path.insert(0,'tools')
from estender_itens import ler_otb
_,_,c2s,_=ler_otb('data/items/items.otb')
t=open('data/items/items.xml',encoding='latin-1').read()
nomes={}
for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*name="([^"]*)"',t):
    a=int(m.group(1) or m.group(2)); b=int(m.group(1) or m.group(3))
    for i in range(a,b+1): nomes[i]=m.group(4)
C=sys.argv[1]; aplicar=len(sys.argv)>2
orig={}
for f in glob.glob(C+'/**/*.lua',recursive=True):
    rel=os.path.relpath(f,C); q=rel.split('/')[0]; nome='/'.join(rel.split('/')[1:])
    orig[(q,nome.replace(' ','_').replace('/','__'))]=f
N=r'(\d{3,5})'
PADS=[r'getItemById\(\s*'+N, r'createItem\(\s*'+N, r'transform\(\s*'+N, r'\bitemid\s*[=~]=\s*'+N, r'getId\(\)\s*[=~]=\s*'+N,
      r':id\(\s*(?:\d+\s*,\s*)*'+N, r'addItem\(\s*'+N, r'removeItem\(\s*'+N, r'getItemCount\(\s*'+N, r'ItemType\(\s*'+N,
      r'(?<![\w])(?:item|itemId|itemid|itemID|ItemId)\s*=\s*'+N+r'\b', r'hasItem\(\s*'+N, r'doPlayerAddItem\(\s*[^,]+,\s*'+N,
      r'getItemCountById\(\s*'+N, r'getItemCount\(\s*'+N]
PAD=re.compile('|'.join('(?:%s)'%p for p in PADS))
total=0
for f in sorted(glob.glob('data/scripts/quests_canary/**/*.lua',recursive=True)):
    rel=os.path.relpath(f,'data/scripts/quests_canary'); q=rel.split('/')[0]; nome='/'.join(rel.split('/')[1:])
    o=orig.get((q,nome))
    if not o: continue
    lo=open(o,encoding='utf-8',errors='replace').read().splitlines()
    todas=open(f,encoding='latin-1').read().split('\n')
    lp=todas[1:]
    sm=difflib.SequenceMatcher(None,lo,lp,autojunk=False)
    mudou=False
    for tag,i1,i2,j1,j2 in sm.get_opcodes():
        if tag not in('equal','replace'): continue
        for k,(a,b) in enumerate(zip(lo[i1:i2],lp[j1:j2])):
            novo=b
            def troca(m):
                g=[i for i in range(1,len(m.groups())+1) if m.group(i)][0]
                n=int(m.group(g))
                if n in c2s and c2s[n]!=n and re.search(r'(?<![\w.])%d(?![\w.])'%n,a):
                    print('%s | %d (%s) -> %d (%s) | %s'%(rel,n,nomes.get(n,'?'),c2s[n],nomes.get(c2s[n],'?'),b.strip()[:100]))
                    s0,e0=m.span(g); s,e=m.span()
                    return m.group(0)[:s0-s]+str(c2s[n])+m.group(0)[e0-s:]
                return m.group(0)
            novo=PAD.sub(troca,b)
            if novo!=b:
                total+=1; mudou=True
                todas[1+j1+k]=novo
    if aplicar and mudou:
        open(f,'w',encoding='latin-1').write('\n'.join(todas))
print('linhas:',total,file=sys.stderr)
