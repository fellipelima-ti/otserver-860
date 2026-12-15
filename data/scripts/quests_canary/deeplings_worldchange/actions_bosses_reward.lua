-- FolgaOt: baus de Jaul, Tanjis e Obujos (data-otservbr-global/scripts/actions/worldchanges/deeplings/bosses_reward.lua
-- do Canary, com os ids de item do nosso servidor). So abre para quem matou o boss e terminou a missao do Navigator.
local rewards = {
	[9302] = {
		storage = QS["Storage.DeeplingBosses.Jaul"],
		bossName = "Jaul",
		items = {
			{ rand = true, itemId = { 33990, 34021 } },
			{ itemId = 2152, count = 50 },
			{ itemId = 34224 },
			{ itemId = 34042 },
		},
	},
	[9303] = {
		storage = QS["Storage.DeeplingBosses.Tanjis"],
		bossName = "Tanjis",
		items = {
			{ rand = true, itemId = { 34022, 2144 } },
			{ itemId = 34223 },
			{ itemId = 2152, count = 20 },
			{ itemId = 33990 },
			{ itemId = 34042 },
		},
	},
	[9304] = {
		storage = QS["Storage.DeeplingBosses.Obujos"],
		bossName = "Obujos",
		items = {
			{ rand = true, itemId = { 34023, 7632 } },
			{ itemId = 34222 },
			{ itemId = 34043 },
			{ itemId = 2152, count = 30 },
			{ itemId = 33987 },
		},
	},
}

local bossesReward = Action()
function bossesReward.onUse(player, item, fromPosition, target, toPosition, isHotkey)
	local reward = rewards[QC.uid_of(item)]
	if not reward then
		return false
	end
	if player:getStorageValue(QS["Storage.DeeplingsWorldChange.Crystal"]) < 13 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "The chest is sealed by the Njey. Only someone the Navigator trusts can open it (ask him for a mission).")
		return true
	end
	if player:getStorageValue(reward.storage) ~= 1 then
		player:sendTextMessage(MESSAGE_EVENT_ADVANCE, reward.bossName .. " defends his belongings and will not let you open his chest.")
		return true
	end
	for i = 1, #reward.items do
		local items = reward.items[i]
		if items.rand then
			if math.random(10) == 1 then
				player:addItem(items.itemId[math.random(#items.itemId)], 1)
			end
		else
			player:addItem(items.itemId, items.count or 1)
		end
	end
	player:sendTextMessage(MESSAGE_EVENT_ADVANCE, "You plundered " .. reward.bossName .. "'s chest.")
	player:setStorageValue(reward.storage, 0)
	return true
end
QC.uid_A(bossesReward, 9302, 9303, 9304)
bossesReward:register()
