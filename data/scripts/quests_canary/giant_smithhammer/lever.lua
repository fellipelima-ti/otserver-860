-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local lever = Action()

function lever.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local position = { x = 32780, y = 32231, z = 8 }
	local tile = Tile(Position(position))

	if item.itemid == 1945 and tile:getItemById(387) then
		tile:getItemById(387):remove()
		item:transform(1946)
	elseif item.itemid == 1946 and not tile:getItemById(387) then
		Game.createItem(387, 1, position)
		item:transform(1945)
	end
	return true
end

QC.uid_A(lever, 30024)
lever:register()
