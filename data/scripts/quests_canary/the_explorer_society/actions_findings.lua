-- FolgaOt: portado do Canary (opentibiabr) por tools/portar_quests_canary.py
local UniqueTable = {
	-- Chests uniques
	[14029] = {
		-- Uzgod's Family Brooch
		rewardItemId = 4845,
		storageMission = QS["Storage.Quest.U7_6.ExplorerSociety.JoiningTheExplorers"],
		storageMissionValue = 3,
		storageQuestlineValue = 3,
	},
	[14030] = {
		-- Wrinkled parchment
		rewardItemId = 4857,
		storageMission = QS["Storage.Quest.U7_6.ExplorerSociety.TheBonelordSecret"],
		storageMissionValue = 31,
		storageQuestlineValue = 30,
	},
	[14031] = {
		-- Strange powder
		rewardItemId = 33974,
		storageMission = QS["Storage.Quest.U7_6.ExplorerSociety.TheOrcPowder"],
		storageMissionValue = 34,
		storageQuestlineValue = 33,
	},
	[14032] = {
		-- Elven poetry book
		rewardItemId = 6108,
		storageMission = QS["Storage.Quest.U7_6.ExplorerSociety.TheElvenPoetry"],
		storageMissionValue = 37,
		storageQuestlineValue = 36,
	},
	[14033] = {
		-- Memory stone
		rewardItemId = 4852,
		storageMission = QS["Storage.Quest.U7_6.ExplorerSociety.TheMemoryStone"],
		storageMissionValue = 40,
		storageQuestlineValue = 39,
	},
	[14034] = {
		-- Spectral dress
		rewardItemId = 4847,
		storageMission = QS["Storage.Quest.U7_6.ExplorerSociety.TheSpectralDress"],
		storageMissionValue = 49,
		storageQuestlineValue = 48,
	},
	[14035] = {
		-- Damage logbook
		rewardItemId = 41378,
		storageMission = QS["Storage.Quest.U7_6.ExplorerSociety.CalassaQuest"],
		storageMissionValue = 2,
		storageQuestlineValue = 0,
	},
	-- Others uniques
	[40041] = {
		-- Funeral urn
		rewardItemId = 4858,
		storageMission = QS["Storage.Quest.U7_6.ExplorerSociety.TheLizardUrn"],
		storageMissionValue = 28,
		storageQuestlineValue = 27,
	},
}

local explorerSocietyFindings = Action()
function explorerSocietyFindings.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local uniqueItem = UniqueTable[QC.uid_of(item)]
	if not uniqueItem then
		return true
	end
	if player:getStorageValue(QC.uid_of(item)) >= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The " .. getItemName(uniqueItem.itemId) .. " is empty.")
		return true
	end
	if player:getStorageValue(uniqueItem.storageMission) ~= uniqueItem.storageMissionValue then
		player:addItem(uniqueItem.rewardItemId, 1)
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You have found a " .. getItemName(uniqueItem.rewardItemId) .. ".")
		player:setStorageValue(QC.uid_of(item), 1)
		player:setStorageValue(uniqueItem.storageMission, uniqueItem.storageMissionValue)
		if uniqueItem.storageQuestlineValue > 0 then
			player:setStorageValue(QS["Storage.Quest.U7_6.ExplorerSociety.QuestLine"], uniqueItem.storageQuestlineValue)
		end
		return true
	end
end

for index, value in pairs(UniqueTable) do
	QC.uid_A(explorerSocietyFindings, index)
end

explorerSocietyFindings:register()
