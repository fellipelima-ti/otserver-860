-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local function killCheck(player, targetName, taskName, taskStage, taskInfo, taskAltKillCount, taskkillCount)
	if player:getStorageValue(taskName) == taskStage then
		if table.contains(taskInfo, targetName) then
			for k = 1, #taskInfo do
				if taskAltKillCount ~= nil and targetName == taskInfo[k] then
					player:setStorageValue(taskAltKillCount + k - 1, player:getStorageValue(taskAltKillCount + k - 1) + 1)
				end
			end
			player:setStorageValue(taskkillCount, player:getStorageValue(taskkillCount) + 1)
			player:setStorageValue(taskName, player:getStorageValue(taskName)) -- fake update quest tracker
		end
	end
end

local killCounter = QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.KillCount"]

local deathEvent = CreatureEvent("KillingInTheNameOfMonsterDeath")
function deathEvent.onDeath(creature, _corpse, _lastHitKiller, mostDamageKiller)
	local targetName = creature:getName():lower()

	onDeathForParty(creature, mostDamageKiller, function(creature, player)
		local startedTasks, taskId = player:getStartedTasks()
		for i = 1, #startedTasks do
			taskId = startedTasks[i]
			if table.contains(tasks.GrizzlyAdams[taskId].creatures, targetName) then
				if #tasks.GrizzlyAdams[taskId].creatures > 1 then
					for a = 1, #tasks.GrizzlyAdams[taskId].creatures do
						if targetName == tasks.GrizzlyAdams[taskId].creatures[a] then
							if tasks.GrizzlyAdams[taskId].raceName == "Apes" then
								local apes = QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.KongraCount"] + a - 1
								player:setStorageValue(apes, player:getStorageValue(apes) + 1)
							elseif tasks.GrizzlyAdams[taskId].raceName == "Quara Scouts" then
								local scouts = QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.QuaraConstrictorScoutCount"] + a - 1
								player:setStorageValue(scouts, player:getStorageValue(scouts) + 1)
							elseif tasks.GrizzlyAdams[taskId].raceName == "Underwater Quara" then
								local underwater = QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.QuaraConstrictorCount"] + a - 1
								player:setStorageValue(underwater, player:getStorageValue(underwater) + 1)
							elseif tasks.GrizzlyAdams[taskId].raceName == "Nightmares" then
								local nightmares = QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.NightmareCount"] + a - 1
								player:setStorageValue(nightmares, player:getStorageValue(nightmares) + 1)
							elseif tasks.GrizzlyAdams[taskId].raceName == "High Class Lizards" then
								local lizards = QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.LizardChosenCount"] + a - 1
								player:setStorageValue(lizards, player:getStorageValue(lizards) + 1)
							elseif tasks.GrizzlyAdams[taskId].raceName == "Sea Serpents" then
								local serpents = QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.SeaSerpentCount"] + a - 1
								player:setStorageValue(serpents, player:getStorageValue(serpents) + 1)
							elseif tasks.GrizzlyAdams[taskId].raceName == "Drakens" then
								local drakens = QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.DrakenAbominationCount"] + a - 1
								player:setStorageValue(drakens, player:getStorageValue(drakens) + 1)
							end
						end
					end
				end
				local killAmount = player:getStorageValue(killCounter + taskId)
				player:setStorageValue(killCounter + taskId, killAmount + 1)
				player:setStorageValue(KILLSSTORAGE_BASE + taskId, player:getStorageValue(KILLSSTORAGE_BASE + taskId)) -- fake update quest tracker
			end
		end
		-- Minotaurs
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.BudrikMinos"], 0, tasks.Budrik[1].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.MinotaurCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.MinotaurCount"])
		-- Necromancers and Priestesses
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.LugriNecromancers"], 0, tasks.Lugri[1].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.NecromancerCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.NecromancerCount"])
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.LugriNecromancers"], 3, tasks.Lugri[1].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.NecromancerCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.NecromancerCount"])
		-- Green Djinns or Efreets
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.GreenDjinnTask"], 0, tasks.Gabel[1].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.GreenDjinnCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.GreenDjinnCount"])
		-- Blue Djinns or Marids
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.BlueDjinnTask"], 0, tasks.Malor[1].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.BlueDjinnCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.BlueDjinnCount"])
		-- Pirates
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.PirateTask"], 0, tasks.RaymondStriker[1].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.PirateMarauderCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.PirateCount"])
		-- Trolls
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.TrollTask"], 0, tasks.DanielSteelsoul[1].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.TrollCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.TrollCount"])
		-- Goblins
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.GoblinTask"], 0, tasks.DanielSteelsoul[2].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.GoblinCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.GoblinCount"])
		-- Rotworms
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.RotwormTask"], 0, tasks.DanielSteelsoul[3].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.RotwormCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.RotwormCount"])
		-- Cyclops
		killCheck(player, targetName, QS["Storage.Quest.U8_5.KillingInTheNameOf.CyclopsTask"], 0, tasks.DanielSteelsoul[4].creatures, QS["Storage.Quest.U8_5.KillingInTheNameOf.AltKillCount.CyclopsCount"], QS["Storage.Quest.U8_5.KillingInTheNameOf.MonsterKillCount.CyclopsCount"])
	end)
	return true
end

deathEvent:register()

local serverstartup = GlobalEvent("KillingInTheNameOfMonsterDeathStartup")
function serverstartup.onStartup()
	local monsters = Set({}, { insensitive = true })
	for _, task in pairs(tasks.GrizzlyAdams) do
		monsters = monsters:union(task.creatures)
	end

	monsters = monsters:union(tasks.Budrik[1].creatures)
	monsters = monsters:union(tasks.Lugri[1].creatures)
	monsters = monsters:union(tasks.Gabel[1].creatures)
	monsters = monsters:union(tasks.Malor[1].creatures)
	monsters = monsters:union(tasks.RaymondStriker[1].creatures)
	monsters = monsters:union(tasks.DanielSteelsoul[1].creatures)
	monsters = monsters:union(tasks.DanielSteelsoul[2].creatures)
	monsters = monsters:union(tasks.DanielSteelsoul[3].creatures)
	monsters = monsters:union(tasks.DanielSteelsoul[4].creatures)

	for monster in monsters:iter() do
		local mType = MonsterType(monster)
		if not mType then
			print("[KillingInTheNameOfMonsterDeathStartup] monster with name {} is not a valid MonsterType", monster)
		else
			mType:registerEvent("KillingInTheNameOfMonsterDeath")
		end
	end
end
serverstartup:register()
