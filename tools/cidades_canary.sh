#!/bin/bash
# FolgaOt - traz as cidades do Tibia atual (Canary) para o nosso mapa.
# Uso (na pasta do servidor):  tools/cidades_canary.sh <otservbr.otbm> <pasta do canary> <Tibia.dat do cliente> [mapa antigo .otbm]
# Rode sobre o mapa SEM as cidades (ele nunca apaga piso nosso; rodar de novo nao duplica pisos).
set -e
M="$1"; C="$2"; DAT="$3"
python3 tools/estender_itens.py "$DAT" "$C/data/items/items.xml"
cidade() { python3 tools/importar_cidade.py "$M" "$C" "$@"; }
cidade --nome Rathleton --cidade 24 --canary-cidade 20 --area 33480 31790 33760 32080 \
	--npc "Marinheiro Folga@33641,31957,6" --npc "Sacerdotisa Celeste@33593,31899,6" --npc "Alquimista Lia@33611,31886,6" \
	--npc "Mago Teodoro@33622,31883,6" --npc "Armeiro Bruno@33635,31882,6" --npc "Banqueiro Rui@33639,31897,6"
cidade --nome Krailos --cidade 25 --canary-cidade 19 --area 33480 31540 33760 31789 \
	--npc "Marinheiro Folga@33491,31710,6" --npc "Sacerdotisa Celeste@33656,31663,7" --npc "Alquimista Lia@33627,31655,7" \
	--npc "Banqueiro Rui@33638,31661,7" --npc "Armeiro Bruno@33634,31677,7"
cidade --nome Issavi --cidade 26 --canary-cidade 22 --area 33700 31400 34000 31780 \
	--npc "Marinheiro Folga@33902,31462,6" --npc "Sacerdotisa Celeste@33924,31476,5" --npc "Banqueiro Rui@33903,31495,7" \
	--npc "Alquimista Lia@33904,31498,7" --npc "Mago Teodoro@33916,31506,7" --npc "Armeiro Bruno@33948,31506,7"
cidade --nome "Gray Beach" --cidade 28 --canary-cidade 18 --area 33300 31200 33620 31380 \
	--npc "Marinheiro Folga@33444,31321,9" --npc "Sacerdotisa Celeste@33457,31321,7"
cidade --nome Roshamuul --cidade 27 --canary-cidade 21 --area 33370 32130 33960 32640 \
	--npc "Marinheiro Folga@33494,32568,7" --npc "Sacerdotisa Celeste@33542,32383,7" --npc "Alquimista Lia@33526,32385,7" \
	--npc "Banqueiro Rui@33559,32388,7"
# depois das cidades: o resto do mapa do Canary (so onde o nosso mapa nao tem nada),
# os monstros e os NPCs de loja de tudo que veio. ANTIGO = o nosso mapa antes do Canary.
python3 tools/importar_mapa_todo.py "$M" "$C"
if [ -n "$4" ]; then
	python3 tools/importar_monstros.py "$C" "$DAT" --area 0 0 65535 65535 --fora-de "$4"
	python3 tools/importar_npcs.py "$C" "$DAT" --fora-de "$4"
fi
