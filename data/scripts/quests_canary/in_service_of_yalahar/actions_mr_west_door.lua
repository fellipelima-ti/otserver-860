-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local inServiceYalaharWest = Action()
function inServiceYalaharWest.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if QC.uid_of(item) == 3081 then
		if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) >= 24 then
			if item.itemid == 5288 then
				player:teleportTo(toPosition, true)
				item:transform(5289)
				player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.MrWestDoor"], 1)
			end
		end
	elseif QC.uid_of(item) == 3082 then
		if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) >= 24 then
			if item.itemid == 6261 then
				player:teleportTo(toPosition, true)
				item:transform(6262)
				player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.MrWestDoor"], 2)
			end
		end
	end
	return true
end

QC.uid_A(inServiceYalaharWest, 3081, 3082)
inServiceYalaharWest:register()
