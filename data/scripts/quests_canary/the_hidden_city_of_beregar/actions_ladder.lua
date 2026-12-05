-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local dwarvenLadder = Action()
function dwarvenLadder.onUse(player, item, fromPosition, itemEx, toPosition)
	if player:getStorageValue(QS["Storage.DwarvenLegs"]) < 1 then
		player:teleportTo({ x = 32681, y = 31507, z = 10 }, true)
		player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
		return true
	else
		player:say("Zzz Dont working.", TALKTYPE_MONSTER_SAY)
		return true
	end
	return false
end

QC.aid_A(dwarvenLadder, 40022)
dwarvenLadder:register()
