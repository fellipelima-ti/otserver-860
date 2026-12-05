-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local quaraLeaders = {
	["inky"] = QS["Storage.Quest.U8_4.InServiceOfYalahar.QuaraInky"],
	["sharptooth"] = QS["Storage.Quest.U8_4.InServiceOfYalahar.QuaraSharptooth"],
	["splasher"] = QS["Storage.Quest.U8_4.InServiceOfYalahar.QuaraSplasher"],
}

local quaraLeadersKill = CreatureEvent("QuaraLeadersDeath")
function quaraLeadersKill.onDeath(creature)
	local bossStorage = quaraLeaders[creature:getName():lower()]
	if not bossStorage then
		return true
	end

	onDeathForDamagingPlayers(creature, function(creature, player)
		if player:getStorageValue(bossStorage) < 1 then
			player:setStorageValue(bossStorage, 1)
			player:say("You slayed " .. creature:getName() .. ".", TALKTYPE_MONSTER_SAY)
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.QuaraState"], 2)
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Questline"], 41)
			-- StorageValue for Questlog 'Mission 07: A Fishy Mission'
			player:setStorageValue(QS["Storage.Quest.U8_4.InServiceOfYalahar.Mission07"], 4)
		end
	end)
	return true
end

quaraLeadersKill:register()
