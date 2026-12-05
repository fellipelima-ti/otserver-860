-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local config = {
	[1] = { storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Razzagorn"] },
	[2] = { storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Ragiaz"] },
	[3] = { storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Zamulosh"] },
	[4] = { storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Mazoran"] },
	[5] = { storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Tarbaz"] },
	[6] = { storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Shulgrax"] },
	[7] = { storage = QS["Storage.Quest.U10_90.FerumbrasAscension.Plagirath"] },
}

local entrance = MoveEvent()

function entrance.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getLevel() < 150 then
		player:teleportTo(fromPosition)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You need to be at least level 150 to enter.")
		return true
	end

	local complete = true
	for i = 1, #config do
		local storage = config[i].storage
		if player:getStorageValue(storage) ~= 1 then
			complete = false
			break
		end
	end

	if item:getActionId() == 24837 then
		if complete then
			player:teleportTo(Position(33275, 32390, 9))
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			return true
		else
			player:teleportTo(Position(33275, 32390, 8))
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			return true
		end
	elseif item:getActionId() == 24838 then
		if player:getStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.Access"]) < 1 then
			player:teleportTo(Position(33275, 32390, 8))
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "This portal is not yet strong enough to breach the destination dimension.")
			return true
		end
		player:teleportTo(Position(33319, 32317, 13))
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		return true
	end
	return true
end

entrance:type("stepin")
QC.aid_M(entrance, 24837, 24838)
entrance:register()
