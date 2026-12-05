-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local config = {
	[57535] = { tileId = 413, positionTo = { x = 33829, y = 31635, z = 9 } },
	[57536] = { tileId = 414, positionTo = { x = 33831, y = 31635, z = 9 } },
	[57537] = { tileId = 415, positionTo = { x = 33833, y = 31635, z = 9 } },
	[57538] = { tileId = 420, positionTo = { x = 33835, y = 31635, z = 9 } },
}

local destination = { x = 33826, y = 31611, z = 9 }

local tileOne = { x = 33829, y = 31616, z = 9 }

local stepTile = MoveEvent()

function stepTile.onStepIn(player, item, frompos, item2, topos)
	local tiles = config[QC.aid_of(item)]
	if not tiles then
		return true
	end

	local tile = Tile(tileOne):getItemById(413)
	if tiles.tileId == tile then
		player:teleportTo(tile.positionTo)
	else
		player:teleportTo(destination)
	end
	return false
end

QC.aid_M(stepTile, 57535, 57536, 57537, 57538)
stepTile:register()
