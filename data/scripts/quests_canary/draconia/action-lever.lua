-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local lever1 = Action()

function lever1.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local position = { x = 32792, y = 31581, z = 7 }
	if item.itemid == 1945 then
		Tile(position):getItemById(1037):remove()
		item:transform(1946)
	elseif item.itemid == 1946 then
		Game.createItem(1037, 1, position)
		item:transform(1945)
	end
	return true
end

QC.uid_A(lever1, 30006)
lever1:register()

local lever2 = Action()

function lever2.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local position = { x = 32790, y = 31594, z = 7 }
	if item.itemid == 1945 then
		Tile(position):getItemById(1285):remove()
		item:transform(1946)
	elseif item.itemid == 1946 then
		Game.createItem(1285, 1, position)
		item:transform(1945)
	end
	return true
end

QC.uid_A(lever2, 30035)
lever2:register()
