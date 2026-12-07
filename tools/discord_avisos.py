#!/usr/bin/env python3
"""
FolgaOt - manda para o Discord os avisos que o servidor grava na tabela folgaot_avisos
(invasoes, Lua Vermelha, torneio da arena, servidor online...). Roda como servico na VPS (folgaot-discord),
instalado pelo ./configurar-discord.sh. O endereco do webhook fica em /etc/folgaot/discord_webhook (so o root le).
"""
import json
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request

ARQ_WEBHOOK = '/etc/folgaot/discord_webhook'
DIR = sys.argv[1] if len(sys.argv) > 1 else '/opt/helblazer'


def banco():
    cfg = open(DIR + '/config.lua', encoding='latin-1').read()
    return re.search(r'^mysqlDatabase = "([^"]*)"', cfg, re.M).group(1)


def sql(db, consulta):
    r = subprocess.run(['mysql', '-N', '-B', db, '-e', consulta], capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(r.stderr.strip())
    return [linha.split('\t') for linha in r.stdout.splitlines() if linha]


def enviar(url, texto):
    corpo = json.dumps({'username': 'FolgaOt', 'content': texto[:1900]}).encode()
    req = urllib.request.Request(url, data=corpo, headers={'Content-Type': 'application/json', 'User-Agent': 'FolgaOt-avisos'})
    try:
        urllib.request.urlopen(req, timeout=15).read()
        return 0
    except urllib.error.HTTPError as e:
        if e.code == 429:  # limite do Discord: espera o tempo que ele pedir
            try:
                return float(json.loads(e.read().decode()).get('retry_after', 5))
            except Exception:
                return 5
        print('Discord recusou o aviso:', e.code, flush=True)
        return -1


def main():
    url = open(ARQ_WEBHOOK).read().strip()
    db = banco()
    while True:
        try:
            for id_, texto in sql(db, 'SELECT `id`, `texto` FROM `folgaot_avisos` WHERE `enviado` = 0 ORDER BY `id` LIMIT 10'):
                espera = enviar(url, texto.replace('\\n', '\n'))
                if espera > 0:
                    time.sleep(espera)
                    break
                sql(db, 'UPDATE `folgaot_avisos` SET `enviado` = 1 WHERE `id` = %d' % int(id_))
                time.sleep(1)
        except Exception as e:  # banco fora do ar, tabela ainda nao criada...
            print('aviso:', e, flush=True)
        time.sleep(15)


if __name__ == '__main__':
    main()
