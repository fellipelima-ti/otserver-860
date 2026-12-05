-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local secondSealFlame = MoveEvent()

function secondSealFlame.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.SecondSeal"]) < 1 then
		player:setStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.SecondSeal"], 1)
		player:setStorageValue(QS["Storage.Quest.U7_2.TheQueenOfTheBanshees.SecondSealDoor"], 1)
		player:teleportTo(Position(32272, 31849, 15))
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	else
		player:teleportTo(fromPosition, true)
		fromPosition:sendMagicEffect(CONST_ME_TELEPORT)
	end
	return true
end

QC.uid_M(secondSealFlame, 35014)
secondSealFlame:type("stepin")
secondSealFlame:register()
