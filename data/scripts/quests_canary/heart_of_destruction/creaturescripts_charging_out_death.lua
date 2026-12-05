-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local chargingOutDeath = CreatureEvent("ChargingOutDeath")

function chargingOutDeath.onDeath(creature)
	local chargingOutKilled = QC.gsv(QS["GlobalStorage.HeartOfDestruction.OutburstChargingKilled"])
	if chargingOutKilled < 1 then
		local monster = Game.createMonster("Outburst", Position(32234, 31285, 14), false, true)
		if monster then
			local outburstHealth = QC.gsv(QS["GlobalStorage.HeartOfDestruction.OutburstHealth"]) > 0 and QC.gsv(QS["GlobalStorage.HeartOfDestruction.OutburstHealth"]) or 0
			monster:addHealth(-monster:getHealth() + outburstHealth, COMBAT_PHYSICALDAMAGE)
		end
	end
	return true
end

chargingOutDeath:register()
