#!/usr/bin/env python3
"""FolgaOt - exporta os monstros (vida, experiencia, loot e spawns) para docs/monstros_folgaot.xlsx.
Uso (na pasta do servidor): python3 tools/exportar_monstros.py"""
import re, os, glob, json, xml.etree.ElementTree as ET
from collections import Counter
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.utils import get_column_letter

# nomes dos itens por id (items.xml)
nomes={}
for m in re.finditer(r'<item (?:id="(\d+)"|fromid="(\d+)" toid="(\d+)")[^>]*?name="([^"]*)"', open('data/items/items.xml',encoding='latin-1').read()):
    a=int(m.group(1) or m.group(2)); b=int(m.group(1) or m.group(3))
    for i in range(a,b+1): nomes.setdefault(i,m.group(4))
def nome_item(v):
    if v is None: return '?'
    if isinstance(v,int) or str(v).isdigit(): return nomes.get(int(v),'item %s'%v)
    return str(v)

def pct(ch): return round(int(ch)/1000, 3)  # TFS: chance em 100000 -> %

def qtd(mn,mx):
    mx=int(mx or 1); mn=int(mn or 1)
    return str(mx) if mx<=1 else '%d-%d'%(mn,mx)

mons={}
def loot_xml(el, dentro=None, out=None):
    for it in el.findall('item'):
        ident=it.get('id') or it.get('name')
        ch=it.get('chance') or it.get('chance1') or '100000'
        out.append((nome_item(ident), pct(ch), qtd(it.get('countmin'), it.get('countmax')), dentro))
        ins=it.find('inside')
        if ins is not None: loot_xml(ins, nome_item(ident), out)
    return out

idx=open('data/monster/monsters.xml',encoding='latin-1').read()
for nome,arq in re.findall(r'<monster name="([^"]+)" file="([^"]+)"',idx):
    f='data/monster/'+arq
    if not os.path.exists(f): continue
    x=open(f,encoding='latin-1',errors='ignore').read()
    x=re.sub(r'<\?xml[^>]*\?>','',x)
    try: r=ET.fromstring(x)
    except ET.ParseError: r=None
    hp=re.search(r'<health now="(\d+)" max="(\d+)"',x); ex=re.search(r'experience="(\d+)"',x)
    loot=[]
    if r is not None and r.find('loot') is not None: loot=loot_xml(r.find('loot'),None,[])
    mons[nome.lower()]=dict(nome=nome,vida=int(hp.group(2)) if hp else None,exp=int(ex.group(1)) if ex else None,loot=loot)

for f in glob.glob('data/scripts/monsters/**/*.lua',recursive=True):
    x=open(f,errors='ignore').read()
    m=re.search(r'createMonsterType\("([^"]+)"',x)
    if not m: continue
    hp=re.search(r'monster\.health\s*=\s*(\d+)',x); ex=re.search(r'monster\.experience\s*=\s*(\d+)',x)
    loot=[]
    bl=re.search(r'monster\.loot\s*=\s*\{(.*?)\n\}[ \t]*\n',x,re.S)
    if bl:
        for e in re.finditer(r'\{([^{}]*?\bchance\s*=\s*\d+[^{}]*?)\}', bl.group(1)):
            t=e.group(1)
            i=re.search(r'\b(?:id|name)\s*=\s*("([^"]*)"|\d+)',t)
            ident=(i.group(2) if i and i.group(2) is not None else (i.group(1) if i else None))
            ch=re.search(r'\bchance\s*=\s*(\d+)',t).group(1)
            mx=re.search(r'\bmaxCount\s*=\s*(\d+)',t); mn=re.search(r'\bminCount\s*=\s*(\d+)',t)
            loot.append((nome_item(ident),pct(ch),qtd(mn.group(1) if mn else None, mx.group(1) if mx else None),None))
    mons[m.group(1).lower()]=dict(nome=m.group(1),vida=int(hp.group(1)) if hp else None,exp=int(ex.group(1)) if ex else None,loot=loot)

sp=Counter()
for s in ET.parse('data/world/forgotten-spawn.xml').getroot().iter('spawn'):
    for c in s:
        if c.tag=='monster': sp[c.get('name','').lower()]+=1

lista=sorted(mons.values(),key=lambda m:m['nome'].lower())
wb=Workbook()
F=lambda **k: Font(name='Arial', **k)
cab_fill=PatternFill('solid',fgColor='7D150F'); alt=PatternFill('solid',fgColor='F6EFE6')
fino=Side(style='thin',color='D9CFC2')

ws=wb.active; ws.title='Monstros e loot'
cab=['Monstro','Vida','Experiência','Item','Chance','Quantidade']
ws.append(cab)
linhas=0
for i,m in enumerate(lista):
    primeiro=True
    itens=m['loot'] or [(None,None,None,None)]
    for (item,ch,q,dentro) in itens:
        nomeit=item if not dentro or item is None else '%s (dentro de %s)'%(item,dentro)
        ws.append([m['nome'], m['vida'] if primeiro else None, m['exp'] if primeiro else None, nomeit, (ch/100 if ch is not None else None), q])
        r=ws.max_row
        for c in range(1,7):
            cell=ws.cell(r,c); cell.font=F(); cell.border=Border(bottom=fino)
            if i%2: cell.fill=alt
        ws.cell(r,5).number_format='0.0##%'
        primeiro=False; linhas+=1
for c,w in zip(range(1,7),[26,10,13,38,11,12]): ws.column_dimensions[get_column_letter(c)].width=w
for c in range(1,7):
    h=ws.cell(1,c); h.font=F(bold=True,color='FFFFFF'); h.fill=cab_fill; h.alignment=Alignment(horizontal='center')
ws.freeze_panes='A2'; ws.auto_filter.ref='A1:F%d'%ws.max_row
for r in range(2,ws.max_row+1):
    ws.cell(r,2).number_format='#,##0'; ws.cell(r,3).number_format='#,##0'; ws.cell(r,6).alignment=Alignment(horizontal='center')

# resumo
rs=wb.create_sheet('Resumo')
rs.append(['Monstro','Vida','Experiência','No mapa','Itens no loot'])
for m in lista:
    rs.append([m['nome'],m['vida'],m['exp'],sp[m['nome'].lower()],len(m['loot'])])
for c in range(1,6):
    h=rs.cell(1,c); h.font=F(bold=True,color='FFFFFF'); h.fill=cab_fill; h.alignment=Alignment(horizontal='center')
for row in rs.iter_rows(min_row=2):
    for cell in row: cell.font=F()
    row[1].number_format='#,##0'; row[2].number_format='#,##0'
for c,w in zip(range(1,6),[26,10,13,10,13]): rs.column_dimensions[get_column_letter(c)].width=w
rs.freeze_panes='A2'; rs.auto_filter.ref='A1:E%d'%rs.max_row

# como usar
cu=wb.create_sheet('Como usar')
txt=['Lista de monstros do FolgaOt (gerada dos arquivos do servidor em data/monster e data/scripts/monsters).','',
 'Aba "Monstros e loot": uma linha por item que o monstro pode dropar.',
 '  Vida e Experiência aparecem so na primeira linha de cada monstro.',
 '  Chance: chance de cair, em %. O servidor guarda em 100000 (ex.: 100000 = 100%, 1000 = 1%).',
 '  Quantidade: "1-70" = de 1 a 70 unidades; "1" = uma unidade.',
 '  "(dentro de bag)": o item cai dentro de uma bolsa no corpo do monstro.',
 '  Monstro sem item na coluna Item: nao tem loot.','',
 'Aba "Resumo": uma linha por monstro, com quantas vezes ele nasce no mapa (data/world/forgotten-spawn.xml).','',
 'Para mudar valores: edite as colunas Vida, Experiência, Item, Chance e Quantidade e mande a planilha de volta.',
 'Nomes de itens em ingles, como aparecem no jogo.']
for t in txt: cu.append([t])
cu.column_dimensions['A'].width=110
for row in cu.iter_rows():
    for c in row: c.font=F()
cu['A1'].font=F(bold=True)
os.makedirs('docs',exist_ok=True)
wb.save('docs/monstros_folgaot.xlsx')
print(len(lista),'monstros', linhas,'linhas de loot', sum(1 for m in lista if not m['loot']),'sem loot', sum(1 for m in lista for l in m['loot'] if l[0].startswith('item ')),'itens sem nome')
