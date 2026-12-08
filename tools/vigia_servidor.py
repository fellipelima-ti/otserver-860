#!/usr/bin/env python3
"""
FolgaOt - vigia do servidor (roda a cada minuto pelo timer folgaot-vigia, instalado pelo configurar-protecao.sh).

  - servidor TRAVADO (processo vivo, mas o batimento do Lua parou ha mais de 3 minutos): reinicia o servico;
  - servidor caiu e o systemd religou (o numero de reinicios mudou): avisa;
  - servidor voltou a responder: avisa.
Os avisos vao para o Discord (tabela folgaot_avisos, enviada pelo folgaot-discord) e para o log
(journalctl -u folgaot-vigia). O estado fica em /var/lib/folgaot/vigia.json.

Uso: python3 tools/vigia_servidor.py /opt/helblazer [servico]
"""
import json
import os
import re
import subprocess
import sys
import time

DIR = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SERVICO = sys.argv[2] if len(sys.argv) > 2 else "helblazer"
ESTADO = "/var/lib/folgaot/vigia.json"
TRAVADO_APOS = 180      # segundos sem batimento com o processo rodando
TOLERANCIA_INICIO = 300  # o servidor leva um tempo para carregar o mapa ao ligar
TOLERANCIA_SAVE = 600    # reinicio do server save nao e queda


def config(chave):
    t = open(os.path.join(DIR, "config.lua"), encoding="latin-1").read()
    m = re.search(r'^%s\s*=\s*"([^"]*)"' % chave, t, re.M)
    return m.group(1) if m else ""


def sql(consulta):
    r = subprocess.run(["mysql", "-N", "-B", config("mysqlDatabase"), "-e", consulta],
                       capture_output=True, text=True, timeout=20)
    if r.returncode != 0:
        raise RuntimeError(r.stderr.strip())
    return r.stdout.strip()


def avisar(texto):
    print(texto, flush=True)
    try:
        sql("INSERT INTO `folgaot_avisos` (`quando`, `texto`) VALUES (UNIX_TIMESTAMP(), '%s')" % texto.replace("\\", "").replace("'", "''"))
    except Exception as e:  # sem banco, fica so no log
        print("   (nao deu para avisar no Discord: %s)" % e, flush=True)


def servico():
    r = subprocess.run(["systemctl", "show", SERVICO, "-p", "ActiveState", "-p", "NRestarts", "-p", "ActiveEnterTimestampMonotonic"],
                       capture_output=True, text=True)
    d = dict(l.split("=", 1) for l in r.stdout.strip().splitlines() if "=" in l)
    ativo_desde = int(d.get("ActiveEnterTimestampMonotonic", "0") or 0) / 1e6
    return d.get("ActiveState", "?"), int(d.get("NRestarts", "0") or 0), ativo_desde


def uptime():
    return float(open("/proc/uptime").read().split()[0])


def valor(chave):
    try:
        v = sql("SELECT `valor` FROM `folgaot_hoje` WHERE `chave` = '%s'" % chave)
        return int(v) if v else 0
    except Exception:
        return 0


def main():
    os.makedirs(os.path.dirname(ESTADO), exist_ok=True)
    try:
        est = json.load(open(ESTADO))
    except Exception:
        est = {}
    agora = time.time()
    estado, reinicios, ativo_desde = servico()
    no_ar_ha = uptime() - ativo_desde if ativo_desde else 0
    vivo = valor("vivo")
    save = valor("save")
    sem_batimento = agora - vivo if vivo else 99999

    if estado != "active":
        if est.get("estado") == "active":
            avisar(":red_circle: O servidor FolgaOt caiu (servico %s). O sistema tenta religar sozinho." % estado)
        est["estado"] = estado
    else:
        # caiu e o systemd religou entre duas olhadas
        if est.get("estado") == "active" and "reinicios" in est and reinicios > est["reinicios"] and agora - save > TOLERANCIA_SAVE:
            avisar(":warning: O servidor FolgaOt caiu e foi religado automaticamente.")
        # travado: processo vivo, batimento parado
        if no_ar_ha > TOLERANCIA_INICIO and sem_batimento > TRAVADO_APOS:
            if agora - est.get("ultimo_reinicio", 0) > 600:
                avisar(":warning: O servidor FolgaOt travou (sem resposta ha %d min). Reiniciando..." % (sem_batimento // 60))
                subprocess.run(["systemctl", "restart", SERVICO])
                est["ultimo_reinicio"] = agora
                est["avisar_volta"] = True
        elif sem_batimento < 90:
            if est.get("avisar_volta") or est.get("estado") not in (None, "active"):
                if agora - save > TOLERANCIA_SAVE:
                    avisar(":green_circle: O servidor FolgaOt esta online de novo.")
                est["avisar_volta"] = False
            est["estado"] = "active"
        est["reinicios"] = reinicios
    json.dump(est, open(ESTADO, "w"))


if __name__ == "__main__":
    main()
