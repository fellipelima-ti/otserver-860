-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local inquisitionUngreez = Action()

function inquisitionUngreez.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if true then
		if QC.aid_of(item) == 1004 then
			if item.itemid == 5114 then
				player:teleportTo(toPosition, true)
				item:transform(item.itemid + 1)
			elseif item.itemid == 5115 then
				if Creature.checkCreatureInsideDoor(player, toPosition) then
					return true
				end
				if item.itemid == 5115 then
					item:transform(item.itemid - 1)
					return true
				end
			end
		end
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The door seems to be sealed against unwanted intruders.")
	end
	return true
end

QC.aid_A(inquisitionUngreez, 1004)
inquisitionUngreez:register()
