#!/usr/bin/env python3
"""
FolgaOt - revisao de NPCs, quests e loot (so le os arquivos, nao muda nada).

Confere:
  1. NPCs no mapa (forgotten-spawn.xml) que nao tem XML em data/npc;
  2. XML de NPC que aponta para script que nao existe;
  3. scripts de NPC com erro de sintaxe (luac -p) e todos os .lua de data/ (opcional: --lua);
  4. scripts de NPC que nao respondem ao "hi" (sem npcHandler/onCreatureSay/greet);
  5. itens de loot de monstro e de baus de quest que nao existem em items.xml;
  6. NPCs que vendem/compram itens que nao existem (shop no XML ou no script);
  7. quests/NPCs do Canary que usam um storage numero como tabela (X.Sub com X = QS[...] ou X = 12345).

Uso: python3 tools/revisar_npcs_quests.py [--lua]
"""
import glob
import os
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(RAIZ)


def ler(caminho):
    with open(caminho, encoding="latin-1") as f:
        return f.read()


def itens_existentes():
    ids = set()
    texto = ler("data/items/items.xml")
    for m in re.finditer(r'<item\s+id="(\d+)"', texto):
        ids.add(int(m.group(1)))
    for m in re.finditer(r'<item\s+fromid="(\d+)"\s+toid="(\d+)"', texto):
        ids.update(range(int(m.group(1)), int(m.group(2)) + 1))
    return ids


def secao(titulo, linhas, limite=40):
    print(f"\n== {titulo}: {len(linhas)}")
    for l in linhas[:limite]:
        print("   " + l)
    if len(linhas) > limite:
        print(f"   ... e mais {len(linhas) - limite}")


def main():
    problemas = 0
    itens = itens_existentes()

    # NPCs do XML
    npcs = {}  # nome minusculo -> (arquivo, script)
    for f in glob.glob("data/npc/*.xml"):
        texto = ler(f)
        m = re.search(r'<npc[^>]*name="([^"]+)"', texto)
        s = re.search(r'<npc[^>]*script="([^"]+)"', texto)
        if m:
            # o mapa chama o NPC pelo nome do arquivo (data/npc/<nome>.xml)
            npcs[os.path.basename(f)[:-4].lower()] = (f, s.group(1) if s else None)

    # 1. NPCs no mapa sem XML
    spawn = ler("data/world/forgotten-spawn.xml")
    no_mapa = sorted(set(re.findall(r'<npc\s+name="([^"]+)"', spawn)))
    decorativos = set(n.lower() for n in re.findall(r'<npc\s+name="([^"]+)"\s+x="0"\s+y="0"', spawn))
    sem_xml = [n for n in no_mapa if n.lower() not in npcs]
    secao("NPCs no mapa sem XML em data/npc", sem_xml)
    problemas += len(sem_xml)

    # 2. script que nao existe
    sem_script = []
    scripts = {}
    for nome, (f, s) in npcs.items():
        if not s:
            continue
        caminho = os.path.join("data/npc/scripts", s)
        if not os.path.exists(caminho):
            sem_script.append(f"{os.path.basename(f)} -> {s}")
        else:
            scripts[caminho] = f
    secao("NPCs com script que nao existe", sem_script)
    problemas += len(sem_script)

    # 3. sintaxe dos scripts de NPC (e de tudo, com --lua)
    arquivos = list(scripts) + glob.glob("data/npc/lib/**/*.lua", recursive=True)
    if "--lua" in sys.argv:
        arquivos = glob.glob("data/**/*.lua", recursive=True)
    erros = []
    for a in sorted(set(arquivos)):
        r = subprocess.run(["luac", "-p", a], capture_output=True, text=True, errors="replace")
        msg = r.stderr.strip().replace("luac: ", "")
        # o servidor usa LuaJIT: aceita \z nas strings e arquivos com BOM (o luac 5.1 nao)
        if r.returncode != 0 and not msg.endswith(" z'") and "near '\ufffd'" not in msg and not msg.endswith("z'"):
            erros.append(msg)
    secao("Lua com erro de sintaxe", erros)
    problemas += len(erros)

    # 4. scripts que nao respondem a nada
    mudos = []
    for caminho, f in scripts.items():
        t = ler(caminho)
        if os.path.basename(f)[:-4].lower() in decorativos:
            continue  # NPC "objeto" do Canary sem posicao no mapa (nao nasce)
        if not re.search(r"npcHandler|onCreatureSay|FOCUS_GREETSWORDS|addKeyword|setMessage\(MESSAGE_GREET|onSay", t):
            mudos.append(f"{os.path.basename(f)} ({os.path.basename(caminho)})")
    secao("NPCs que nao respondem (script sem handler)", sorted(mudos))
    problemas += len(mudos)

    # 5a. loot de monstro com item que nao existe
    loot_ruim = []
    for f in glob.glob("data/monster/**/*.xml", recursive=True):
        t = ler(f)
        for m in re.finditer(r'<item\s+id="(\d+)"', t):
            if int(m.group(1)) not in itens:
                loot_ruim.append(f"{os.path.basename(f)}: item {m.group(1)}")
    for f in glob.glob("data/scripts/monsters/**/*.lua", recursive=True):
        t = ler(f)
        bloco = re.search(r"monster\.loot\s*=\s*\{(.*?)\n\}", t, re.S)
        if not bloco:
            continue
        for m in re.finditer(r"\bid\s*=\s*(\d+)", bloco.group(1)):
            if int(m.group(1)) not in itens:
                loot_ruim.append(f"{os.path.relpath(f, 'data/scripts/monsters')}: item {m.group(1)}")
    secao("Loot de monstro com item que nao existe", sorted(set(loot_ruim)))
    problemas += len(set(loot_ruim))

    # 5b. baus de quest
    bau_ruim = []
    for f in glob.glob("data/scripts/helblazer/baus_quest*.lua") + glob.glob("data/scripts/helblazer/quests_cidades.lua"):
        t = ler(f)
        for m in re.finditer(r"(?:item|itemid|id)\s*=\s*(\d+)", t):
            i = int(m.group(1))
            if i > 100 and i not in itens:
                bau_ruim.append(f"{os.path.basename(f)}: item {i}")
    secao("Baus de quest com item que nao existe", sorted(set(bau_ruim)))
    problemas += len(set(bau_ruim))

    # 6. lojas de NPC
    loja_ruim = []
    for nome, (f, s) in npcs.items():
        t = ler(f)
        for m in re.finditer(r'parameter key="shop_(?:buyable|sellable)" value="([^"]*)"', t):
            for item in m.group(1).split(";"):
                partes = item.split(",")
                if len(partes) >= 2 and partes[1].strip().isdigit() and int(partes[1]) not in itens:
                    loja_ruim.append(f"{os.path.basename(f)}: {partes[0].strip()} ({partes[1].strip()})")
        if s and os.path.exists(os.path.join("data/npc/scripts", s)):
            st = ler(os.path.join("data/npc/scripts", s))
            for m in re.finditer(r"addBuyableItem\(\{[^}]*\},\s*(\d+)|addSellableItem\(\{[^}]*\},\s*(\d+)|\bitemName\s*=\s*\"[^\"]+\",\s*clientId\s*=\s*(\d+)", st):
                i = int(next(g for g in m.groups() if g))
                if i not in itens:
                    loja_ruim.append(f"{os.path.basename(f)} (script): item {i}")
    secao("Lojas de NPC com item que nao existe", sorted(set(loja_ruim)))
    problemas += len(set(loja_ruim))

    # 7. storage numero usado como tabela
    num_tab = []
    for f in glob.glob("data/scripts/quests_canary/**/*.lua", recursive=True) + glob.glob("data/npc/scripts/canary/*.lua"):
        t = ler(f)
        for var in re.findall(r'local\s+(\w+)\s*=\s*(?:QS\["[^"]+"\]|\d{4,})\s*$', t, re.M):
            if re.search(r'\b%s\.\w' % var, t):
                num_tab.append(f"{os.path.relpath(f, 'data')}: {var}")
    secao("Storage numero usado como tabela (use QSTabela)", sorted(set(num_tab)))
    problemas += len(set(num_tab))

    print(f"\nTotal de problemas: {problemas}  (NPCs: {len(npcs)}, no mapa: {len(no_mapa)}, itens: {len(itens)})")


if __name__ == "__main__":
    main()
