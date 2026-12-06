-- FolgaOt: NPC do Canary (opentibiabr) convertido por tools/converter_npcs_canary.py
-- roda pela camada data/npc/lib/canary_compat.lua
if not CanaryNpc then dofile("data/npc/lib/canary_compat.lua") end
local ambiente = CanaryNpc.ambiente()
local corpo = function()
local internalNpcName = "Khanna"
local npcType = Game.createNpcType(internalNpcName)
local npcConfig = {}

npcConfig.name = internalNpcName
npcConfig.description = internalNpcName

npcConfig.health = 100
npcConfig.maxHealth = npcConfig.health
npcConfig.walkInterval = 0
npcConfig.walkRadius = 2

npcConfig.outfit = {
	lookType = 138,
	lookHead = 59,
	lookBody = 70,
	lookLegs = 93,
	lookFeet = 76,
	lookAddons = 0,
}

npcConfig.flags = {
	floorchange = false,
	profession = "trader",
}
npcConfig.speechBubble = SPEECHBUBBLE_TRADE

npcConfig.voices = {
	interval = 15000,
	chance = 50,
	{ text = "If you need runes, this is the market stall for you!" },
	{ text = "I'm selling magic equipment. Come and have a look." },
}

local itemsTable = {
	["runes"] = {
		{ itemName = "animate dead rune", clientId = 2316, buy = 375 },
		{ itemName = "avalanche rune", clientId = 2274, buy = 64 },
		{ itemName = "blank rune", clientId = 2260, buy = 20 },
		{ itemName = "chameleon rune", clientId = 2291, buy = 210 },
		{ itemName = "convince creature rune", clientId = 2290, buy = 80 },
		{ itemName = "cure poison rune", clientId = 2266, buy = 65 },
		{ itemName = "destroy field rune", clientId = 2261, buy = 15 },
		{ itemName = "desintegrate rune", clientId = 2310, buy = 26 },
		{ itemName = "energy field rune", clientId = 2277, buy = 38 },
		{ itemName = "energy wall rune", clientId = 2279, buy = 85 },
		{ itemName = "energy bomb rune", clientId = 2262, buy = 203 },
		{ itemName = "explosion rune", clientId = 2313, buy = 31 },
		{ itemName = "fire bomb rune", clientId = 2305, buy = 147 },
		{ itemName = "fire field rune", clientId = 2301, buy = 28 },
		{ itemName = "fire wall rune", clientId = 2303, buy = 61 },
		{ itemName = "fireball rune", clientId = 2302, buy = 30 },
		{ itemName = "great fireball rune", clientId = 2304, buy = 64 },
		{ itemName = "heavy magic missile rune", clientId = 2311, buy = 12 },
		{ itemName = "holy missile rune", clientId = 2295, buy = 16 },
		{ itemName = "icicle rune", clientId = 2271, buy = 30 },
		{ itemName = "intense healing rune", clientId = 2265, buy = 95 },
		{ itemName = "light magic missile rune", clientId = 2287, buy = 4 },
		{ itemName = "magic wall rune", clientId = 2293, buy = 116 },
		{ itemName = "paralyze rune", clientId = 2278, buy = 700 },
		{ itemName = "poison bomb rune", clientId = 2286, buy = 85 },
		{ itemName = "poison field rune", clientId = 2285, buy = 21 },
		{ itemName = "poison wall rune", clientId = 2289, buy = 52 },
		{ itemName = "stalagmite rune", clientId = 2292, buy = 12 },
		{ itemName = "stone shower rune", clientId = 2288, buy = 41 },
		{ itemName = "sudden death rune", clientId = 2268, buy = 162 },
		{ itemName = "thunderstorm rune", clientId = 2315, buy = 52 },
		{ itemName = "ultimate healing rune", clientId = 2273, buy = 175 },
		{ itemName = "wild growth rune", clientId = 2269, buy = 160 },
	},
	["wands"] = {
		{ itemName = "hailstorm rod", clientId = 2183, buy = 15000 },
		{ itemName = "moonlight rod", clientId = 2186, buy = 1000 },
		{ itemName = "necrotic rod", clientId = 2185, buy = 5000 },
		{ itemName = "northwind rod", clientId = 8911, buy = 7500 },
		{ itemName = "snakebite rod", clientId = 2182, buy = 500 },
		{ itemName = "springsprout rod", clientId = 8912, buy = 18000 },
		{ itemName = "terra rod", clientId = 2181, buy = 10000 },
		{ itemName = "underworld rod", clientId = 8910, buy = 22000 },
		{ itemName = "wand of cosmic energy", clientId = 2189, buy = 10000 },
		{ itemName = "wand of decay", clientId = 2188, buy = 5000 },
		{ itemName = "wand of draconia", clientId = 8921, buy = 7500 },
		{ itemName = "wand of dragonbreath", clientId = 2191, buy = 1000 },
		{ itemName = "wand of inferno", clientId = 2187, buy = 15000 },
		{ itemName = "wand of starstorm", clientId = 8920, buy = 18000 },
		{ itemName = "wand of voodoo", clientId = 8922, buy = 22000 },
		{ itemName = "wand of vortex", clientId = 2190, buy = 500 },
	},
	["exercise weapons"] = {
		{ itemName = "durable exercise rod", clientId = 55283, buy = 1250000, count = 1800 },
		{ itemName = "durable exercise wand", clientId = 55284, buy = 1250000, count = 1800 },
		{ itemName = "exercise rod", clientId = 48556, buy = 347222, count = 500 },
		{ itemName = "exercise wand", clientId = 48557, buy = 347222, count = 500 },
		{ itemName = "lasting exercise rod", clientId = 55289, buy = 10000000, count = 14400 },
		{ itemName = "lasting exercise wand", clientId = 55290, buy = 10000000, count = 14400 },
	},
	["creature products"] = {
		{ itemName = "bashmu fang", clientId = 56820, sell = 600 },
		{ itemName = "bashmu feather", clientId = 56820, sell = 350 },
		{ itemName = "bashmu tongue", clientId = 56820, sell = 400 },
		{ itemName = "blue goanna scale", clientId = 51559, sell = 230 },
		{ itemName = "crystal ball", clientId = 2192, buy = 650 },
		{ itemName = "fafnar symbol", clientId = 51443, sell = 950 },
		{ itemName = "goanna claw", clientId = 51561, sell = 950 },
		{ itemName = "goanna meat", clientId = 51560, sell = 190 },
		{ itemName = "lamassu hoof", clientId = 51441, sell = 330 },
		{ itemName = "lamassu horn", clientId = 51442, sell = 240 },
		{ itemName = "life crystal", clientId = 2177, sell = 85 },
		{ itemName = "lizard heart", clientId = 51340, sell = 530 },
		{ itemName = "manticore ear", clientId = 51440, sell = 310 },
		{ itemName = "manticore tail", clientId = 51439, sell = 220 },
		{ itemName = "mind stone", clientId = 2178, sell = 170 },
		{ itemName = "old girtablilu carapace", clientId = 56972, sell = 570 },
		{ itemName = "red goanna scale", clientId = 51558, sell = 270 },
		{ itemName = "scorpion charm", clientId = 56822, sell = 620 },
		{ itemName = "sphinx feather", clientId = 51437, sell = 470 },
		{ itemName = "sphinx tiara", clientId = 51438, sell = 360 },
	},
	["shields"] = {
		{ itemName = "spellbook", clientId = 6120, buy = 150 },
		{ itemName = "spellbook of enlightenment", clientId = 8900, sell = 4000 },
		{ itemName = "spellbook of lost souls", clientId = 8903, sell = 19000 },
		{ itemName = "spellbook of mind control", clientId = 8902, sell = 13000 },
		{ itemName = "spellbook of warding", clientId = 8901, sell = 8000 },
	},
	["others"] = {
		{ itemName = "spellwand", clientId = 7735, sell = 299 },
	},
}

npcConfig.shop = {}
for _, categoryTable in pairs(itemsTable) do
	for _, itemTable in ipairs(categoryTable) do
		table.insert(npcConfig.shop, itemTable)
	end
end

local keywordHandler = KeywordHandler:new()
local npcHandler = NpcHandler:new(keywordHandler)

npcType.onThink = function(npc, interval)
	npcHandler:onThink(npc, interval)
end

npcType.onAppear = function(npc, creature)
	npcHandler:onAppear(npc, creature)
end

npcType.onDisappear = function(npc, creature)
	npcHandler:onDisappear(npc, creature)
end

npcType.onMove = function(npc, creature, fromPosition, toPosition)
	npcHandler:onMove(npc, creature, fromPosition, toPosition)
end

npcType.onSay = function(npc, creature, type, message)
	npcHandler:onSay(npc, creature, type, message)
end

npcType.onCloseChannel = function(npc, creature)
	npcHandler:onCloseChannel(npc, creature)
end

local items = {
	[VOCATION.BASE_ID.SORCERER] = 3074,
	[VOCATION.BASE_ID.DRUID] = 3066,
}

local function creatureSayCallback(npc, creature, type, message)
	local player = Player(creature)
	local playerId = player:getId()

	if not npcHandler:checkInteraction(npc, creature) then
		return false
	end

	local categoryTable = itemsTable[message:lower()]
	local itemId = items[player:getVocation():getBaseId()]
	if MsgContains(message, "first rod") or MsgContains(message, "first wand") then
		if player:isMage() then
			if player:getStorageValue(62011) == -1 then
				npcHandler:say("So you ask me for a {" .. ItemType(itemId):getName() .. "} to begin your adventure?", npc, creature)
				npcHandler:setTopic(playerId, 1)
			else
				npcHandler:say("What? I have already gave you one {" .. ItemType(itemId):getName() .. "}!", npc, creature)
			end
		else
			npcHandler:say("Sorry, you aren't a druid either a sorcerer.", npc, creature)
		end
	elseif MsgContains(message, "yes") then
		if npcHandler:getTopic(playerId) == 1 then
			player:addItem(itemId, 1)
			npcHandler:say("Here you are young adept, take care yourself.", npc, creature)
			player:setStorageValue(62011, 1)
		end
		npcHandler:setTopic(playerId, 0)
	elseif MsgContains(message, "no") and npcHandler:getTopic(playerId) == 1 then
		npcHandler:say("Ok then.", npc, creature)
		npcHandler:setTopic(playerId, 0)
	elseif categoryTable then
		local remainingCategories = npc:getRemainingShopCategories(message:lower(), itemsTable)
		npcHandler:say("Of course, just browse through my wares. You can also look at " .. remainingCategories .. ".", npc, player)
		npc:openShopWindowTable(player, categoryTable)
	end
	return true
end

npcHandler:setCallback(CALLBACK_MESSAGE_DEFAULT, creatureSayCallback)
npcHandler:setMessage(MESSAGE_SENDTRADE, "Of course, just browse through my wares. Or do you want to look only at " .. GetFormattedShopCategoryNames(itemsTable) .. ".")
npcHandler:addModule(FocusModule:new(), npcConfig.name, true, true, true)

-- On buy npc shop message
npcType.onBuyItem = function(npc, player, itemId, subType, amount, ignore, inBackpacks, totalCost)
	npc:sellItem(player, itemId, amount, subType, 0, ignore, inBackpacks)
end
-- On sell npc shop message
npcType.onSellItem = function(npc, player, itemId, subtype, amount, ignore, name, totalCost)
	player:sendTextMessage(MESSAGE_TRADE, string.format("Sold %ix %s for %i gold.", amount, name, totalCost))
end
-- On check npc shop message (look item)
npcType.onCheckItem = function(npc, player, clientId, subType) end

npcType:register(npcConfig)

end
setfenv(corpo, ambiente)
local ok, erro = pcall(corpo)
if not ok then print("[NPC Canary] Khanna: " .. tostring(erro)) end
CanaryNpc.ligar(ambiente)
