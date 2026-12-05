-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local teleportplayer = { x = 33269, y = 31832, z = 1 }

local chairteleport = Action()

function chairteleport.onUse(player, item, frompos, item2, topos)
	if player:getStorageValue(QS["Storage.Quest.U9_4.LiquidBlackQuest.Visitor"]) == 2 then
		player:teleportTo(teleportplayer)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Teleport.")
		player:setStorageValue(QS["Storage.Quest.U9_4.LiquidBlackQuest.Visitor"], 3)
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "Empty.")
	end

	return true
end

QC.uid_A(chairteleport, 57744)
chairteleport:register()
