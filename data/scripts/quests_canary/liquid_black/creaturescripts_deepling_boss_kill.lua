-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local bosses = {
	["jaul"] = { status = 2, storage = QS["Storage.DeeplingBosses.Jaul"] },
	["tanjis"] = { status = 3, storage = QS["Storage.DeeplingBosses.Tanjis"] },
	["obujos"] = { status = 4, storage = QS["Storage.DeeplingBosses.Obujos"] },
}

local deeplingBosses = CreatureEvent("DeeplingBossDeath")
function deeplingBosses.onDeath(creature)
	local bossConfig = bosses[creature:getName():lower()]
	if not bossConfig then
		return true
	end
	onDeathForDamagingPlayers(creature, function(creature, player)
		if player:getStorageValue(QS["Storage.DeeplingBosses.DeeplingStatus"]) < bossConfig.status then
			player:setStorageValue(QS["Storage.DeeplingBosses.DeeplingStatus"], bossConfig.status)
		end
		player:setStorageValue(bossConfig.storage, 1)
	end)
end

deeplingBosses:register()
