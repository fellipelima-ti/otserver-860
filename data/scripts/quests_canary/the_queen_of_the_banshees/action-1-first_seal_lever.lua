-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local leverFirstSeal = Action()

function leverFirstSeal.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local wall = firstSealTable[QC.uid_of(item)]
	if not wall then
		return false
	end

	if QC.uid_of(item) == 30012 then
		if item.itemid == 1945 then
			Position(wall.position):removeItem(1497)
			Position(wall.position):createItem(369)
			item:transform(1946)
			return true
		elseif item.itemid == 1946 then
			Position(wall.position):removeItem(369)
			Position(wall.position):createItem(1497)
			item:transform(1945)
			return true
		end
		return false
	end

	if item.itemid == 1945 then
		Position(wall.position):removeItem(1497)
		if wall.revert == true then
			addEvent(Position.revertItem, 100 * 1000, wall.position, 1497)
		end
		item:transform(1946)
	elseif item.itemid == 1946 then
		if Position(wall.position):createItem(1497) then
			stopEvent(Position.revertItem)
			item:transform(1945)
			return true
		end
		item:transform(1945)
	end
	return true
end

for index, value in pairs(firstSealTable) do
	QC.uid_A(leverFirstSeal, index)
end

leverFirstSeal:register()
