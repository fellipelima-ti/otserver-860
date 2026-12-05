-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local theLostAsura = Action()
function theLostAsura.onUse(player, item, fromPosition, itemEx, toPosition)
	player:teleportTo({ x = 32966, y = 31460, z = 1 }) -- Where to tp to 33672, 31884, 5
	player:getPosition():sendMagicEffect(CONST_ME_TELEPORT)
	return true
end

QC.aid_A(theLostAsura, 12441)
theLostAsura:register()
