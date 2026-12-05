-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local dreamerTicTac = Action()
function dreamerTicTac.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	item:transform(item.itemid == 1945 and 1946 or 1945)

	if item.itemid ~= 1945 then
		return true
	end

	local position = Position(32838, 32264, 14)
	Game.createItem(2638, 8, position)
	Game.createItem(2639, 12, { x = 32839, y = 32263, z = 14 })
	return true
end

QC.uid_A(dreamerTicTac, 2272)
dreamerTicTac:register()
