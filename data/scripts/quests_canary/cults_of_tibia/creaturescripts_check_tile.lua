-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local checkTile = CreatureEvent("CheckTile")
function checkTile.onThink(creature, interval)
	if creature:getName():lower() == "the corruptor of souls" then
		if QC.gsv(QS["Game.CheckTile"]) < os.time() then
			local pos = creature:getPosition()
			Game.setStorageValue(QS["Game.healthSoul"], creature:getHealth())
			creature:remove()
			Game.createMonster("the remorseless corruptor", pos)
		end
	end
	return true
end

checkTile:register()
