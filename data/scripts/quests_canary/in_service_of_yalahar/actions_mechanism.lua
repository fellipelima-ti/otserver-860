-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local mechanisms = {
	[3091] = { pos = { x = 32744, y = 31161, z = 5 }, value = 21 }, -- Alchemist
	[3092] = { pos = { x = 32744, y = 31164, z = 5 }, value = 21 },
	[3093] = { pos = { x = 32833, y = 31269, z = 5 }, value = 24 }, -- Trade
	[3094] = { pos = { x = 32833, y = 31266, z = 5 }, value = 24 },
	[3095] = { pos = { x = 32729, y = 31200, z = 5 }, value = 29 }, -- Arena
	[3096] = { pos = { x = 32734, y = 31200, z = 5 }, value = 29 },
	[3097] = { pos = { x = 32776, y = 31141, z = 5 }, value = 35 }, -- Cemetery
	[3098] = { pos = { x = 32776, y = 31145, z = 5 }, value = 35 },
	[3099] = { pos = { x = 32874, y = 31202, z = 5 }, value = 41 }, -- Sunken
	[3100] = { pos = { x = 32869, y = 31202, z = 5 }, value = 41 },
	[3101] = { pos = { x = 32856, y = 31251, z = 5 }, value = 45 }, -- Factory
	[3102] = { pos = { x = 32854, y = 31248, z = 5 }, value = 45 },
}

local mechanisms2 = {
	[1018] = { pos = { x = 32773, y = 31116, z = 7 } },
	[1019] = { pos = { x = 32780, y = 31115, z = 7 } },
}

local inServiceYalaharMechanism = Action()
function inServiceYalaharMechanism.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	if mechanisms[QC.uid_of(item)] then
		if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) >= mechanisms[QC.uid_of(item)].value then
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:teleportTo(mechanisms[QC.uid_of(item)].pos)
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The gate mechanism won't move. You probably have to find a way around until you figure out how to operate the gate.")
		end
	elseif mechanisms2[QC.uid_of(item)] then
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		player:teleportTo(mechanisms2[QC.uid_of(item)].pos)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	end
	return true
end

QC.uid_A(inServiceYalaharMechanism, 1018, 1019)
for value = 3091, 3102 do
	QC.uid_A(inServiceYalaharMechanism, value)
end
inServiceYalaharMechanism:register()
