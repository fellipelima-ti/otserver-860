-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local config = {
	{ leverpos = Position(32891, 32590, 11) },
	{ leverpos = Position(32843, 32649, 11) },
	{ leverpos = Position(32808, 32613, 11) },
	{ leverpos = Position(32775, 32583, 11) },
	{ leverpos = Position(32756, 32494, 11) },
	{ leverpos = Position(32799, 32556, 11) },
}

local function revertLever(position)
	local leverItem = Tile(position):getItemById(1946)
	if leverItem then
		leverItem:transform(1945)
	end
end

local function revertWall(position)
	local wallItem = Tile(Position(32864, 32556, 11)):getItemById(3474)
	if not wallItem then
		Game.createItem(3474, 1, Position(32864, 32556, 11))
	end
end

local lever = Action()
function lever.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if item.itemid == 1946 then
		player:say("It doesn't move.", TALKTYPE_MONSTER_SAY)
		return true
	end
	addEvent(revertLever, 10 * 60 * 1000, toPosition)
	return item:transform(1946)
end

QC.aid_A(lever, 12129)
lever:register()

local function wallRemove(player, item)
	local wall = Tile(Position(32864, 32556, 11)):getItemById(3474)
	if wall then
		wall:remove()
		Position(32864, 32556, 11):sendMagicEffect(CONST_ME_MAGIC_RED)
		addEvent(revertWall, 10 * 1000, toPosition)
		return item:transform(item.itemid == 1945 and 1946 or 1945)
	else
		player:say("The lever won't budge", TALKTYPE_MONSTER_SAY)
		return true
	end
end

local gate = Action()
function gate.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local wall = Tile(Position(32864, 32556, 11)):getItemById(3474)
	for i = 1, #config do
		local table = config[i]
		if Tile(table.leverpos):getItemById(1945) then
			if QC.uid_of(item) == 1041 then
				wallRemove(player, item)
				return true
			end
			return player:say("It doesn't move.", TALKTYPE_MONSTER_SAY)
		elseif i == #config then
			wallRemove(player, item)
			return true
		end
	end
	return true
end

QC.uid_A(gate, 1040, 1041)
gate:register()
