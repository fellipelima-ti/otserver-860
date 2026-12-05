-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local fount = MoveEvent()

function fount.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return
	end
	if player:getStorageValue(QS["Storage.Quest.U11_02.ForgottenKnowledge.Phial"]) >= 1 then
		player:teleportTo(Position(32722, 32242, 8))
		player:getPosition():sendMagicEffect(CONST_ME_WATERSPLASH)
		return true
	else
		player:teleportTo(Position(32614, 32269, 7))
		player:getPosition():sendMagicEffect(CONST_ME_WATERSPLASH)
	end
	return true
end

fount:type("stepin")
fount:id(45135, 45136, 45137, 45138)
fount:register()
