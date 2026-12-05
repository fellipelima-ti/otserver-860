-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local lastFightTeleport = MoveEvent()

function lastFightTeleport.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if QC.uid_of(item) == 7809 then
		if player:getStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"]) == 51 then
			if QC.gsv(QS["Storage.Quest.U8_4.InServiceOfYalahar.LastFight"]) ~= 1 then
				player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
				player:teleportTo(Position(32783, 31174, 10))
				player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
				player:say("The apparatus in the centre looks odd! You should inspect it.", TALKTYPE_MONSTER_SAY)
			end
		else
			player:teleportTo(fromPosition)
		end
	elseif QC.uid_of(item) == 7810 then
		if QC.gsv(QS["Storage.Quest.U8_4.InServiceOfYalahar.LastFight"]) ~= 1 then
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
			player:teleportTo(Position(32784, 31178, 9))
			player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		else
			player:teleportTo(fromPosition)
		end
	end
	return true
end

lastFightTeleport:type("stepin")
QC.uid_M(lastFightTeleport, 7809, 7810)
lastFightTeleport:register()
