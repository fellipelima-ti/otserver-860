-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local pirate = MoveEvent()

function pirate.onStepIn(creature, item, position, fromPosition)
	local player = creature:getPlayer()
	if not player then
		return true
	end

	if player:getStorageValue(QS["Storage.Quest.U8_1.SecretService.TBIMission03"]) == 1 then
		player:setStorageValue(QS["Storage.Quest.U8_1.SecretService.TBIMission03"], 2)
		Game.createMonster("pirate buccaneer", Position(32641, 32733, 7))
		Game.createMonster("pirate buccaneer", Position(32642, 32733, 7))
	end
	return true
end

pirate:type("stepin")
QC.aid_M(pirate, 12571)
pirate:register()
