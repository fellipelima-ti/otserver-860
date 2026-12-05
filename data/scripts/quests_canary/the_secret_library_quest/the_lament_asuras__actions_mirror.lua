-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local goPos = Position(32814, 32754, 9)

local actions_asura_mirror = Action()

function actions_asura_mirror.onUse(player, item, fromPosition, itemEx, toPosition)
	if player:getStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.Asuras.FlammingOrchid"]) >= 1 and player:getStorageValue(QS["Storage.Quest.U11_80.TheSecretLibrary.Asuras.Questline"]) >= 1 then
		if player:getLevel() >= 250 then
			player:teleportTo(goPos)
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		else
			player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You do not have enough level.")
		end
	else
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You do not have permission.")
	end
end

QC.aid_A(actions_asura_mirror, 4910)
actions_asura_mirror:register()
