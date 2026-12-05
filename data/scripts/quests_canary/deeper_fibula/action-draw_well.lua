-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local drawWell = Action()

function drawWell.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	player:teleportTo({ x = 32172, y = 32439, z = 8 })
	return true
end

QC.aid_A(drawWell, 15005)
drawWell:register()
