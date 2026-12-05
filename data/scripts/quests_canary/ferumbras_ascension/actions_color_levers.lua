-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local ferumbrasAscendantColorLevers = Action()
function ferumbrasAscendantColorLevers.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.FirstDoor"]) >= 1 then
		item:transform(item.itemid == 10044 and 10045 or 10044)
		return true
	end
	if QC.aid_of(item) == 54381 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.ColorLever"]) < 1 then
			local rand = math.random(4)
			player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.ColorLever"], rand)
			player:getPosition():sendMagicEffect(166 + rand)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You choose the colour of decay.")
		end
	elseif QC.aid_of(item) == 54382 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.ColorLever"]) == 1 then
			player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.FirstDoor"], 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You select the correct colour.")
			toPosition:sendMagicEffect(CONST_ME_POFF)
		end
	elseif QC.aid_of(item) == 54383 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.ColorLever"]) == 3 then
			player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.FirstDoor"], 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You select the correct colour.")
			toPosition:sendMagicEffect(CONST_ME_POFF)
		end
	elseif QC.aid_of(item) == 54384 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.ColorLever"]) == 4 then
			player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.FirstDoor"], 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You select the correct colour.")
			toPosition:sendMagicEffect(CONST_ME_POFF)
		end
	elseif QC.aid_of(item) == 54385 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.ColorLever"]) == 2 then
			player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.FirstDoor"], 1)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You select the correct colour.")
			toPosition:sendMagicEffect(CONST_ME_POFF)
		end
	end
	item:transform(item.itemid == 10044 and 10045 or 10044)
	return true
end

QC.aid_A(ferumbrasAscendantColorLevers, 54381, 54382, 54383, 54384, 54385)
ferumbrasAscendantColorLevers:register()
