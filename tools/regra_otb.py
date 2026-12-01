"""FolgaOt - regra que transforma os atributos do Tibia.dat nas marcacoes do items.otb (aprendida dos itens 8.60)."""


def flags_do_dat(at):
	f = 0
	if 'notwalkable' in at:
		f |= 1 << 0
	if 'blockprojectile' in at:
		f |= 1 << 1
	if 'notpathable' in at:
		f |= 1 << 2
	if 'elevation' in at:
		f |= 1 << 3
	if 'multiuse' in at:
		f |= 1 << 4
	if 'pickupable' in at:
		f |= 1 << 5
	if 'notmoveable' not in at and 'ground' not in at and not any(k in at for k in ('groundborder', 'onbottom', 'ontop')):
		f |= 1 << 6
	if 'stackable' in at:
		f |= 1 << 7
	if any(k in at for k in ('groundborder', 'onbottom', 'ontop')):
		f |= 1 << 13
	if 'writable' in at or 'writableonce' in at:
		f |= 1 << 14
	if 'rotateable' in at:
		f |= 1 << 15
	if 'hangable' in at:
		f |= 1 << 16
	if 'hookeast' in at:
		f |= 1 << 17  # VERTICAL
	if 'hooksouth' in at:
		f |= 1 << 18  # HORIZONTAL
	if 'look' in at:
		f |= 1 << 23
	return f


def grupo_do_dat(at):
	if 'ground' in at:
		return 1
	if 'container' in at:
		return 2
	if 'fluid' in at:
		return 12
	if 'splash' in at:
		return 11
	return 0


def topo_do_dat(at):
	if 'groundborder' in at:
		return 1
	if 'onbottom' in at:
		return 2
	if 'ontop' in at:
		return 3
	return None
