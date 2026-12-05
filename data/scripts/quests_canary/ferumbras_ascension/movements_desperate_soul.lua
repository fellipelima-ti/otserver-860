-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local desperateSoul = MoveEvent()

function desperateSoul.onStepIn(creature, item, position, fromPosition)
	if not creature:isMonster() or creature:getName():lower() ~= "desperate soul" then
		return true
	end

	creature:remove()
	position:sendMagicEffect(CONST_ME_POFF)

	local player = Tile(fromPosition):getTopCreature()
	if player and player:isPlayer() then
		player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.FerumbrasEssence"], 1)
		addEvent(function()
			player:setStorageValue(QS["Storage.Quest.U10_90.FerumbrasAscension.FerumbrasEssence"], 0)
		end, 2 * 60 * 1000)
	end

	return true
end

desperateSoul:type("stepin")
QC.aid_M(desperateSoul, 54390)
desperateSoul:register()
