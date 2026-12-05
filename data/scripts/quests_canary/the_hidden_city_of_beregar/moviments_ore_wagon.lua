-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local oreWagon = MoveEvent()

function oreWagon.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U8_4.TheHiddenCityOfBeregar.OreWagon"]) ~= 1 then
		player:setStorageValue(QS["Storage.Quest.U8_4.TheHiddenCityOfBeregar.OreWagon"], 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found the entrance to the hidden city of Beregar and may now use the ore wagon.")
	end
	return true
end

oreWagon:type("stepin")
QC.aid_M(oreWagon, 50091)
oreWagon:register()
